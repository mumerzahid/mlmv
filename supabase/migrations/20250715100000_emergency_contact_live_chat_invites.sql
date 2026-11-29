-- Emergency contact live chat invites and participant role.

alter table public.emergency_session_participants
  drop constraint if exists emergency_session_participants_role_check;

alter table public.emergency_session_participants
  add constraint emergency_session_participants_role_check
  check (role in ('owner', 'supporter', 'emergency_contact'));

create table if not exists public.emergency_chat_invites (
  id uuid primary key default gen_random_uuid(),
  emergency_id uuid not null references public.emergency_sessions (id) on delete cascade,
  contact_email text not null,
  contact_name text not null default '',
  contact_phone text not null default '',
  token text not null unique,
  invited_user_id text,
  claimed_user_id text,
  claimed_at timestamptz,
  created_at timestamptz not null default now()
);

create index if not exists emergency_chat_invites_emergency_id_idx
  on public.emergency_chat_invites (emergency_id);

create index if not exists emergency_chat_invites_token_idx
  on public.emergency_chat_invites (token);

alter table public.emergency_chat_invites enable row level security;

drop policy if exists emergency_chat_invites_owner_insert on public.emergency_chat_invites;
create policy emergency_chat_invites_owner_insert on public.emergency_chat_invites
  for insert with check (
    exists (
      select 1 from public.emergency_sessions es
      where es.id = emergency_id
        and es.user_id = public.requesting_user_id()
    )
  );

drop policy if exists emergency_chat_invites_owner_select on public.emergency_chat_invites;
create policy emergency_chat_invites_owner_select on public.emergency_chat_invites
  for select using (
    exists (
      select 1 from public.emergency_sessions es
      where es.id = emergency_id
        and es.user_id = public.requesting_user_id()
    )
  );

-- Claim invite: token holder joins the live session as emergency_contact.
create or replace function public.claim_emergency_chat_invite(invite_token text)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  invite_row public.emergency_chat_invites%rowtype;
  requester text;
begin
  requester := public.requesting_user_id();
  if requester is null or requester = '' then
    raise exception 'Authentication required';
  end if;

  select * into invite_row
  from public.emergency_chat_invites
  where token = invite_token
  limit 1;

  if not found then
    raise exception 'Invalid invite token';
  end if;

  if invite_row.claimed_user_id is not null
      and invite_row.claimed_user_id <> requester then
    raise exception 'Invite already claimed';
  end if;

  if not exists (
    select 1 from public.emergency_sessions es
    where es.id = invite_row.emergency_id
      and es.is_live = true
  ) then
    raise exception 'Emergency session is no longer live';
  end if;

  update public.emergency_chat_invites
  set
    claimed_user_id = requester,
    claimed_at = coalesce(claimed_at, now())
  where id = invite_row.id;

  insert into public.emergency_session_participants (
    emergency_id,
    user_id,
    role,
    last_seen_at
  )
  values (
    invite_row.emergency_id,
    requester,
    'emergency_contact',
    now()
  )
  on conflict (emergency_id, user_id) do update
  set role = excluded.role,
      last_seen_at = excluded.last_seen_at;

  return invite_row.emergency_id;
end;
$$;

grant execute on function public.claim_emergency_chat_invite(text) to authenticated;
