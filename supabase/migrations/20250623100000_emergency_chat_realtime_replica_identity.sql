-- Realtime postgres_changes with RLS requires FULL replica identity so Supabase
-- can evaluate policies for every subscriber (not just the inserting user).

alter table public.emergency_messages replica identity full;
alter table public.emergency_session_participants replica identity full;
