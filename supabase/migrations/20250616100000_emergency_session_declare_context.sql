alter table public.emergency_sessions
  add column if not exists who_are_you_with text not null default '',
  add column if not exists current_situation text not null default '',
  add column if not exists current_location_address text not null default '',
  add column if not exists temporary_contacts jsonb not null default '[]'::jsonb,
  add column if not exists is_tracking_enabled boolean not null default false,
  add column if not exists tracking_duration text not null default '1m';
