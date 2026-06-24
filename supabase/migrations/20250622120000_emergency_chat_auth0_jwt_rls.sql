-- Emergency chat RLS: match Hasura user UUIDs in Supabase (text columns holding UUID strings).
--
-- Verified: emergency_sessions.user_id stores plain UUIDs (36 chars), e.g.
--   982cc4fd-60c1-45b6-8bc9-d8347d46f12c
-- NOT Auth0 subject strings (auth0|...).
--
-- Do NOT use auth.uid() here: Supabase casts JWT "sub" to uuid, and Auth0 "sub"
-- is auth0|... which causes: invalid input syntax for type uuid.
--
-- The app sends the Auth0/Hasura JWT to Supabase (lib/state/supabase_client.dart)
-- and stores claims['x-hasura-user-id'] in user_id / sender_id columns — that claim
-- is the same UUID format as emergency_sessions.user_id.

create or replace function public.requesting_user_id()
returns text
language sql
stable
as $$
  select nullif(
    auth.jwt() -> 'https://hasura.io/jwt/claims' ->> 'x-hasura-user-id',
    ''
  );
$$;

-- PARTICIPANTS SELECT
drop policy if exists emergency_participants_select on public.emergency_session_participants;
create policy emergency_participants_select on public.emergency_session_participants
  for select using (
    user_id = public.requesting_user_id()
    or exists (
      select 1 from public.emergency_sessions es
      where es.id = emergency_id
        and es.user_id = public.requesting_user_id()
    )
  );

-- PARTICIPANTS INSERT
drop policy if exists emergency_participants_insert on public.emergency_session_participants;
create policy emergency_participants_insert on public.emergency_session_participants
  for insert with check (
    exists (
      select 1 from public.emergency_sessions es
      where es.id = emergency_id
        and es.user_id = public.requesting_user_id()
    )
  );

-- PARTICIPANTS UPDATE (presence)
drop policy if exists emergency_participants_update on public.emergency_session_participants;
create policy emergency_participants_update on public.emergency_session_participants
  for update using (user_id = public.requesting_user_id())
  with check (user_id = public.requesting_user_id());

-- MESSAGES SELECT
drop policy if exists emergency_messages_select on public.emergency_messages;
create policy emergency_messages_select on public.emergency_messages
  for select using (
    exists (
      select 1 from public.emergency_sessions es
      where es.id = emergency_id
        and (
          es.user_id = public.requesting_user_id()
          or exists (
            select 1 from public.emergency_session_participants esp
            where esp.emergency_id = es.id
              and esp.user_id = public.requesting_user_id()
          )
        )
    )
  );

-- MESSAGES INSERT
drop policy if exists emergency_messages_insert on public.emergency_messages;
create policy emergency_messages_insert on public.emergency_messages
  for insert with check (
    sender_id = public.requesting_user_id()
    and exists (
      select 1 from public.emergency_sessions es
      where es.id = emergency_id
        and es.is_live = true
        and (
          es.user_id = public.requesting_user_id()
          or exists (
            select 1 from public.emergency_session_participants esp
            where esp.emergency_id = es.id
              and esp.user_id = public.requesting_user_id()
          )
        )
    )
  );

-- PUSH TOKENS
drop policy if exists user_push_tokens_select on public.user_push_tokens;
create policy user_push_tokens_select on public.user_push_tokens
  for select using (user_id = public.requesting_user_id());

drop policy if exists user_push_tokens_upsert on public.user_push_tokens;
create policy user_push_tokens_upsert on public.user_push_tokens
  for all using (user_id = public.requesting_user_id())
  with check (user_id = public.requesting_user_id());
