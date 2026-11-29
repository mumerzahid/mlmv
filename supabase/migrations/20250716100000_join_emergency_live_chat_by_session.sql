-- Join live emergency chat by session id (shared invite link, no per-contact token).
-- Authenticated user becomes an emergency_contact participant on that session.

create or replace function public.join_emergency_live_chat(target_session_id uuid)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  requester text;
begin
  requester := public.requesting_user_id();
  if requester is null or requester = '' then
    raise exception 'Authentication required';
  end if;

  if not exists (
    select 1 from public.emergency_sessions es
    where es.id = target_session_id
      and es.is_live = true
  ) then
    raise exception 'Emergency session is no longer live';
  end if;

  -- Owner already has access; do not change their role.
  if exists (
    select 1 from public.emergency_sessions es
    where es.id = target_session_id
      and es.user_id = requester
  ) then
    return target_session_id;
  end if;

  insert into public.emergency_session_participants (
    emergency_id,
    user_id,
    role,
    last_seen_at
  )
  values (
    target_session_id,
    requester,
    'emergency_contact',
    now()
  )
  on conflict (emergency_id, user_id) do update
  set last_seen_at = excluded.last_seen_at;

  return target_session_id;
end;
$$;

grant execute on function public.join_emergency_live_chat(uuid) to authenticated;
