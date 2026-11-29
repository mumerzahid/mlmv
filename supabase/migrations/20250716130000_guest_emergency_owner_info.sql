-- Expose emergency declarer (session owner) to guest live chat clients.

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
    'owner_user_id', session_row.user_id,
    'is_live', true
  );
end;
$$;

grant execute on function public.guest_emergency_chat_info(uuid) to anon, authenticated;
