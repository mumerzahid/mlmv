-- Guest live chat (no Auth0): shared session link opens chat directly.
-- RPCs are security definer and callable with the anon key.

create or replace function public.guest_emergency_chat_info(target_session_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  session_row public.emergency_sessions%rowtype;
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

  return jsonb_build_object(
    'ok', true,
    'session_id', session_row.id,
    'incident_type', coalesce(session_row.incident_type, 'Emergency'),
    'is_live', true
  );
end;
$$;

create or replace function public.guest_list_emergency_messages(target_session_id uuid)
returns setof public.emergency_messages
language plpgsql
security definer
set search_path = public
as $$
begin
  if not exists (
    select 1 from public.emergency_sessions es
    where es.id = target_session_id
      and es.is_live = true
  ) then
    raise exception 'Emergency session is no longer live';
  end if;

  return query
  select m.*
  from public.emergency_messages m
  where m.emergency_id = target_session_id
  order by m.created_at asc;
end;
$$;

create or replace function public.guest_send_emergency_message(
  target_session_id uuid,
  guest_id text,
  display_name text,
  message_body text,
  message_type text default 'text'
)
returns public.emergency_messages
language plpgsql
security definer
set search_path = public
as $$
declare
  inserted public.emergency_messages%rowtype;
  clean_name text;
  clean_body text;
  clean_guest text;
  clean_type text;
begin
  clean_guest := nullif(trim(guest_id), '');
  clean_name := nullif(trim(display_name), '');
  clean_body := nullif(trim(message_body), '');
  clean_type := coalesce(nullif(trim(message_type), ''), 'text');

  if clean_guest is null or length(clean_guest) < 8 then
    raise exception 'Invalid guest id';
  end if;
  if clean_name is null or length(clean_name) < 1 then
    raise exception 'Display name required';
  end if;
  if clean_body is null or length(clean_body) < 1 then
    raise exception 'Message required';
  end if;
  if length(clean_name) > 80 then
    clean_name := left(clean_name, 80);
  end if;
  if length(clean_body) > 2000 then
    raise exception 'Message too long';
  end if;
  if clean_type not in ('text', 'location') then
    clean_type := 'text';
  end if;

  if not exists (
    select 1 from public.emergency_sessions es
    where es.id = target_session_id
      and es.is_live = true
  ) then
    raise exception 'Emergency session is no longer live';
  end if;

  insert into public.emergency_messages (
    emergency_id,
    sender_id,
    sender_name,
    body,
    is_system,
    message_type
  )
  values (
    target_session_id,
    'guest:' || clean_guest,
    clean_name,
    clean_body,
    false,
    clean_type
  )
  returning * into inserted;

  return inserted;
end;
$$;

grant execute on function public.guest_emergency_chat_info(uuid) to anon, authenticated;
grant execute on function public.guest_list_emergency_messages(uuid) to anon, authenticated;
grant execute on function public.guest_send_emergency_message(uuid, text, text, text, text)
  to anon, authenticated;
