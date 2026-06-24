-- READ-ONLY: run this first in Supabase SQL Editor to see what ID format you store.
-- Do not change data. Use the results to choose the correct RLS migration.

-- 1) Column types on emergency chat tables
select
  table_name,
  column_name,
  data_type,
  udt_name
from information_schema.columns
where table_schema = 'public'
  and table_name in (
    'emergency_sessions',
    'emergency_session_participants',
    'emergency_messages',
    'user_push_tokens'
  )
  and column_name in ('user_id', 'sender_id')
order by table_name, column_name;

-- 2) Sample stored IDs (look for "auth0|" prefix vs plain UUID)
select 'emergency_sessions' as source, user_id as id, length(user_id) as len
from public.emergency_sessions
where user_id is not null
limit 5;

select 'emergency_session_participants' as source, user_id as id, length(user_id) as len
from public.emergency_session_participants
limit 10;

select 'emergency_messages' as source, sender_id as id, length(sender_id) as len
from public.emergency_messages
limit 10;

-- 3) How to interpret
--   id is plain UUID (36 chars, with hyphens) -> use requesting_user_id() reading
--     JWT x-hasura-user-id (NOT auth.uid(), which uses Auth0 "sub" = auth0|...)
--   id starts with "auth0|" -> different setup; do not use auth.uid() either
--   column udt_name = uuid -> policies can compare with requesting_user_id()::uuid
--     only if the JWT claim is also plain UUID (same as your emergency_sessions data)
