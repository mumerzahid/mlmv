-- Let every participant in a room see all other participants (for avatars + online).
-- Direct self-join in RLS caused infinite recursion (42P17); use SECURITY DEFINER.

create or replace function public.is_emergency_session_participant(p_emergency_id uuid)
returns boolean
language sql
security definer
stable
set search_path = public
as $$
  select exists (
    select 1
    from public.emergency_session_participants esp
    where esp.emergency_id = p_emergency_id
      and esp.user_id = public.requesting_user_id()
  );
$$;

drop policy if exists emergency_participants_select on public.emergency_session_participants;
create policy emergency_participants_select on public.emergency_session_participants
  for select using (public.is_emergency_session_participant(emergency_id));
