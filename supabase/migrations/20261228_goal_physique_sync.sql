-- Enable real-time Goal Physique sync between assigned trainers and clients
-- Safe to run multiple times (idempotent)

-- 1. Ensure goal columns exist on public.inbody_scans
alter table public.inbody_scans
  add column if not exists target_weight double precision default 75.0,
  add column if not exists target_body_fat double precision default 18.0,
  add column if not exists target_muscle double precision default 35.0,
  add column if not exists target_weeks integer default 12;

-- 2. RLS: Assigned trainers can read, insert, and update their assigned clients' inbody_scans
alter table public.inbody_scans enable row level security;

drop policy if exists "Assigned trainers can view client inbody_scans" on public.inbody_scans;
create policy "Assigned trainers can view client inbody_scans"
  on public.inbody_scans for select to authenticated
  using (
    exists (
      select 1 from public.coach_assignments ca
      where ca.coach_id = auth.uid()
        and ca.member_id = public.inbody_scans.user_id
        and ca.active = true
    )
  );

drop policy if exists "Assigned trainers can update client inbody_scans" on public.inbody_scans;
create policy "Assigned trainers can update client inbody_scans"
  on public.inbody_scans for update to authenticated
  using (
    exists (
      select 1 from public.coach_assignments ca
      where ca.coach_id = auth.uid()
        and ca.member_id = public.inbody_scans.user_id
        and ca.active = true
    )
  )
  with check (
    exists (
      select 1 from public.coach_assignments ca
      where ca.coach_id = auth.uid()
        and ca.member_id = public.inbody_scans.user_id
        and ca.active = true
    )
  );

drop policy if exists "Assigned trainers can insert client inbody_scans" on public.inbody_scans;
create policy "Assigned trainers can insert client inbody_scans"
  on public.inbody_scans for insert to authenticated
  with check (
    exists (
      select 1 from public.coach_assignments ca
      where ca.coach_id = auth.uid()
        and ca.member_id = public.inbody_scans.user_id
        and ca.active = true
    )
  );
