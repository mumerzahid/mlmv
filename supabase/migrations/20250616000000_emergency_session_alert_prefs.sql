alter table public.emergency_sessions
  add column if not exists send_sms boolean not null default true,
  add column if not exists send_email boolean not null default true;
