-- Guest live chat: resolve declarer name from owner messages and expose owner_user_id.

create or replace function public.guest_emergency_chat_info(target_session_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  session_row public.emergency_sessions%rowtype;
  owner_name text;
  system_owner_name text;
  invited jsonb;
begin
  select * into session_row
  from public.emergency_sessions
  where id = target_session_id
  limit 1;

  if not found then
    return jsonb_build_object('ok', false, 'error', 'not_found');
  end if;

  if session_row.is_live is not true then
    return jsonb_build_object('ok', false, 'error', 'not_live');
  end if;

  owner_name := nullif(trim(session_row.owner_display_name), '');
  if lower(coalesce(owner_name, '')) in ('a user', 'emergency declarer') then
    owner_name := null;
  end if;

  if owner_name is null then
    select (regexp_match(m.body, '^(.+?) declared an emergency'))[1]
    into system_owner_name
    from public.emergency_messages m
    where m.emergency_id = target_session_id
      and m.is_system = true
      and m.body ilike '% declared an emergency%'
    order by m.created_at asc
    limit 1;

    owner_name := nullif(trim(system_owner_name), '');
    if lower(coalesce(owner_name, '')) in ('a user', 'emergency declarer') then
      owner_name := null;
    end if;
  end if;

  if owner_name is null then
    select nullif(trim(m.sender_name), '')
    into owner_name
    from public.emergency_messages m
    where m.emergency_id = target_session_id
      and m.is_system = false
      and m.sender_id = session_row.user_id
    order by m.created_at asc
    limit 1;

    if lower(coalesce(owner_name, '')) in ('a user', 'emergency declarer') then
      owner_name := null;
    end if;
  end if;

  invited := coalesce(session_row.live_chat_invited_contacts, '[]'::jsonb);
  if jsonb_array_length(invited) = 0 then
    select coalesce(
      jsonb_agg(
        jsonb_build_object(
          'name', nullif(trim(contact.value ->> 'name'), ''),
          'kind', 'temporary'
        )
      ) filter (where nullif(trim(contact.value ->> 'name'), '') is not null),
      '[]'::jsonb
    )
    into invited
    from jsonb_array_elements(session_row.temporary_contacts) as contact(value);
  end if;

  return jsonb_build_object(
    'ok', true,
    'session_id', session_row.id,
    'incident_type', coalesce(session_row.incident_type, 'Emergency'),
    'owner_name', owner_name,
    'owner_user_id', session_row.user_id,
    'invited_contacts', coalesce(invited, '[]'::jsonb),
    'is_live', true
  );
end;
$$;

grant execute on function public.guest_emergency_chat_info(uuid) to anon, authenticated;

-- Backfill stored owner names from the declarer's first chat message when possible.
update public.emergency_sessions es
set owner_display_name = src.sender_name
from (
  select distinct on (m.emergency_id)
    m.emergency_id,
    m.sender_name
  from public.emergency_messages m
  inner join public.emergency_sessions s on s.id = m.emergency_id
  where m.is_system = false
    and m.sender_id = s.user_id
    and nullif(trim(m.sender_name), '') is not null
    and lower(trim(m.sender_name)) not in ('a user', 'emergency declarer')
  order by m.emergency_id, m.created_at asc
) as src
where es.id = src.emergency_id
  and lower(trim(coalesce(es.owner_display_name, ''))) in ('', 'a user', 'emergency declarer');
