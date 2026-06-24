-- Emergency group chat: one room per live emergency session.
-- Run in Supabase Dashboard → SQL Editor → New query → paste → Run.
--
-- Note: user_id columns use text to match emergency_sessions.user_id (Hasura UUID strings).

create table if not exists public.emergency_session_participants (
  emergency_id uuid not null references public.emergency_sessions (id) on delete cascade,
  user_id text not null,
  role text not null check (role in ('owner', 'supporter')),
  joined_at timestamptz not null default now(),
  primary key (emergency_id, user_id)
);

create table if not exists public.emergency_messages (
  id uuid primary key default gen_random_uuid(),
  emergency_id uuid not null references public.emergency_sessions (id) on delete cascade,
  sender_id text not null,
  sender_name text not null default '',
  body text not null,
  is_system boolean not null default false,
  created_at timestamptz not null default now()
);

create index if not exists emergency_messages_emergency_id_created_at_idx
  on public.emergency_messages (emergency_id, created_at);

alter table public.emergency_session_participants enable row level security;
alter table public.emergency_messages enable row level security;

-- Hasura JWT user UUID (x-hasura-user-id) — see 20250622120000_emergency_chat_auth0_jwt_rls.sql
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

-- RLS policies (no self-reference on emergency_session_participants).

drop policy if exists emergency_participants_select on public.emergency_session_participants;
create policy emergency_participants_select on public.emergency_session_participants
  for select using (
    user_id = public.requesting_user_id()
    or exists (
      select 1 from public.emergency_sessions es
      where es.id = emergency_id and es.user_id = public.requesting_user_id()
    )
  );

drop policy if exists emergency_participants_insert on public.emergency_session_participants;
create policy emergency_participants_insert on public.emergency_session_participants
  for insert with check (
    exists (
      select 1 from public.emergency_sessions es
      where es.id = emergency_id and es.user_id = public.requesting_user_id()
    )
  );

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
            where esp.emergency_id = es.id and esp.user_id = public.requesting_user_id()
          )
        )
    )
  );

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
            where esp.emergency_id = es.id and esp.user_id = public.requesting_user_id()
          )
        )
    )
  );

-- Realtime for live chat (ignore error if already added)
do $$
begin
  alter publication supabase_realtime add table public.emergency_messages;
exception
  when duplicate_object then null;
end $$;
