-- Live chat enhancements: message types, presence, push tokens.
-- user_id uses text to match emergency_sessions.user_id.

alter table public.emergency_messages
  add column if not exists message_type text not null default 'text'
    check (message_type in ('text', 'location'));

alter table public.emergency_session_participants
  add column if not exists last_seen_at timestamptz;

create table if not exists public.user_push_tokens (
  user_id text not null,
  token text not null,
  platform text not null default 'unknown',
  updated_at timestamptz not null default now(),
  primary key (user_id, token)
);

create index if not exists user_push_tokens_user_id_idx
  on public.user_push_tokens (user_id);

alter table public.user_push_tokens enable row level security;

drop policy if exists user_push_tokens_select on public.user_push_tokens;
create policy user_push_tokens_select on public.user_push_tokens
  for select using (user_id = public.requesting_user_id());

drop policy if exists user_push_tokens_upsert on public.user_push_tokens;
create policy user_push_tokens_upsert on public.user_push_tokens
  for all using (user_id = public.requesting_user_id())
  with check (user_id = public.requesting_user_id());

-- Realtime for participant presence updates.
do $$
begin
  alter publication supabase_realtime add table public.emergency_session_participants;
exception
  when duplicate_object then null;
end $$;

drop policy if exists emergency_participants_update on public.emergency_session_participants;
create policy emergency_participants_update on public.emergency_session_participants
  for update using (user_id = public.requesting_user_id())
  with check (user_id = public.requesting_user_id());
