-- Unit 45 InBody Machine Integration Schema
-- Supports Lookin'Body Web webhook, USB CSV bulk import, QR/Sheet scan, and manual logs.

create table if not exists public.inbody_scans (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  machine_member_id text not null default '',
  member_name text,
  source text not null default 'manual',
  status text not null default 'matched' check (status in ('matched', 'unmatched')),
  weight double precision not null,
  body_fat_percent double precision not null,
  muscle_mass double precision not null,
  water_content double precision not null default 58.0,
  skeletal_mass double precision not null default 30.0,
  extra_metrics jsonb not null default '{}'::jsonb,
  raw_payload jsonb not null default '{}'::jsonb,
  scanned_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

create index if not exists idx_inbody_scans_user_scanned
  on public.inbody_scans (user_id, scanned_at desc);

create index if not exists idx_inbody_scans_machine_id
  on public.inbody_scans (machine_member_id);

create index if not exists idx_inbody_scans_status
  on public.inbody_scans (status);

alter table public.inbody_scans enable row level security;

drop policy if exists "Users can view their own InBody scans" on public.inbody_scans;
create policy "Users can view their own InBody scans"
  on public.inbody_scans
  for select
  to authenticated
  using (user_id = auth.uid());

drop policy if exists "Users can insert their own InBody scans" on public.inbody_scans;
create policy "Users can insert their own InBody scans"
  on public.inbody_scans
  for insert
  to authenticated
  with check (user_id = auth.uid());

-- Allow Realtime subscriptions on inbody_scans
alter publication supabase_realtime add table public.inbody_scans;
