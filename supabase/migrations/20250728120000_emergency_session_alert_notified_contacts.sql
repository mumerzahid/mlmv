-- Track contacts who already received SMS/email invitations for a session,
-- including which content was sent (standard alert / live chat / live location).
-- Stored shape (jsonb array):
-- [
--   {
--     "name": "...", "email": "...", "phone": "...", "relation": "...",
--     "received_alert": true,
--     "received_live_chat": false,
--     "received_live_location": false
--   }
-- ]
alter table public.emergency_sessions
  add column if not exists alert_notified_contacts jsonb not null default '[]'::jsonb;
