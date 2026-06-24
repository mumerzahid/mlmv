-- Superseded by 20250622120000_emergency_chat_auth0_jwt_rls.sql for Auth0 IDs.
-- Kept for reference: fixes infinite recursion (42P17) without SECURITY DEFINER.
-- Run 20250622120000 instead if you see uuid errors with auth0|... user IDs.

drop function if exists public.user_can_access_emergency(uuid);

-- PARTICIPANTS SELECT
drop policy if exists emergency_participants_select on public.emergency_session_participants;

create policy emergency_participants_select
on public.emergency_session_participants
for select
using (
  user_id = public.requesting_user_id()
  or exists (
    select 1
    from public.emergency_sessions es
    where es.id = emergency_id
      and es.user_id = public.requesting_user_id()
  )
);

-- MESSAGES SELECT
drop policy if exists emergency_messages_select on public.emergency_messages;

create policy emergency_messages_select
on public.emergency_messages
for select
using (
  exists (
    select 1
    from public.emergency_sessions es
    where es.id = emergency_id
      and (
        es.user_id = public.requesting_user_id()
        or exists (
          select 1
          from public.emergency_session_participants esp
          where esp.emergency_id = es.id
            and esp.user_id = public.requesting_user_id()
        )
      )
  )
);

-- MESSAGES INSERT
drop policy if exists emergency_messages_insert on public.emergency_messages;

create policy emergency_messages_insert
on public.emergency_messages
for insert
with check (
  sender_id = public.requesting_user_id()
  and exists (
    select 1
    from public.emergency_sessions es
    where es.id = emergency_id
      and es.is_live = true
      and (
        es.user_id = public.requesting_user_id()
        or exists (
          select 1
          from public.emergency_session_participants esp
          where esp.emergency_id = es.id
            and esp.user_id = public.requesting_user_id()
        )
      )
  )
);
