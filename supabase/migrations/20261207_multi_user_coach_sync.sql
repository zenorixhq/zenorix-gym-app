-- Unit 45 Multi-User Coach Assignment & Workout Plan Sync (100+ members)
-- Self-contained: creates base tables if 20261204_multi_user_rls.sql wasn't run yet.

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  email text not null default '',
  phone text not null default '',
  role text not null default 'member' check (role in ('member', 'trainer', 'admin')),
  gym_branch text not null default 'Vyttila',
  avatar_url text not null default '',
  created_at timestamptz not null default now()
);

create table if not exists public.coach_assignments (
  id uuid primary key default gen_random_uuid(),
  coach_id uuid references auth.users(id) on delete cascade,
  member_id uuid references auth.users(id) on delete cascade,
  branch text not null default 'Vyttila',
  active boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.coach_assignments enable row level security;

-- 1. Extend public.profiles with email and multi-role RLS policies
alter table public.profiles
  add column if not exists email text not null default '';

drop policy if exists "Users can insert own profile" on public.profiles;
create policy "Users can insert own profile"
  on public.profiles for insert to authenticated
  with check (id = auth.uid());

drop policy if exists "Admins can view all profiles" on public.profiles;
create policy "Admins can view all profiles"
  on public.profiles for select to authenticated
  using (
    exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'admin'
    )
  );

drop policy if exists "Admins can update all profiles" on public.profiles;
create policy "Admins can update all profiles"
  on public.profiles for update to authenticated
  using (
    exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'admin'
    )
  );

drop policy if exists "Trainers can view assigned member profiles" on public.profiles;
create policy "Trainers can view assigned member profiles"
  on public.profiles for select to authenticated
  using (
    exists (
      select 1 from public.coach_assignments ca
      where ca.coach_id = auth.uid()
        and ca.member_id = profiles.id
        and ca.active = true
    )
  );

-- 2. Extend public.coach_assignments for pre-login (email/phone) + post-login (member_id) assignments
alter table public.coach_assignments
  alter column member_id drop not null,
  alter column coach_id drop not null;

alter table public.coach_assignments
  add column if not exists member_email text not null default '',
  add column if not exists member_phone text not null default '',
  add column if not exists member_name text not null default '',
  add column if not exists coach_name text not null default '',
  add column if not exists updated_at timestamptz not null default now();

create index if not exists idx_coach_assignments_member_id
  on public.coach_assignments (member_id, active);

create index if not exists idx_coach_assignments_member_email
  on public.coach_assignments (lower(member_email), active);

create index if not exists idx_coach_assignments_coach
  on public.coach_assignments (coach_id, active);

drop policy if exists "Members read own coach assignment" on public.coach_assignments;
create policy "Members read own coach assignment"
  on public.coach_assignments for select to authenticated
  using (
    member_id = auth.uid()
    or lower(member_email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );

drop policy if exists "Members link pre-login assignment" on public.coach_assignments;
create policy "Members link pre-login assignment"
  on public.coach_assignments for update to authenticated
  using (
    member_id is null
    and lower(member_email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  )
  with check (member_id = auth.uid());

drop policy if exists "Trainers read their assigned clients" on public.coach_assignments;
create policy "Trainers read their assigned clients"
  on public.coach_assignments for select to authenticated
  using (coach_id = auth.uid() and active = true);

drop policy if exists "Admins manage all coach assignments" on public.coach_assignments;
create policy "Admins manage all coach assignments"
  on public.coach_assignments for all to authenticated
  using (
    exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'admin'
    )
  )
  with check (
    exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'admin'
    )
  );

-- 3. Create public.member_workout_plans for coach-assigned plans & client workout queues
create table if not exists public.member_workout_plans (
  id uuid primary key default gen_random_uuid(),
  member_id uuid not null unique references auth.users(id) on delete cascade,
  coach_id uuid references auth.users(id) on delete set null,
  custom_plan jsonb,
  upcoming_workouts jsonb not null default '[]'::jsonb,
  assigned_program_id text,
  logged_workouts jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.member_workout_plans enable row level security;

drop policy if exists "Members manage own workout plans" on public.member_workout_plans;
create policy "Members manage own workout plans"
  on public.member_workout_plans for all to authenticated
  using (member_id = auth.uid())
  with check (member_id = auth.uid());

drop policy if exists "Assigned coaches manage client workout plans" on public.member_workout_plans;
create policy "Assigned coaches manage client workout plans"
  on public.member_workout_plans for all to authenticated
  using (
    exists (
      select 1 from public.coach_assignments ca
      where ca.coach_id = auth.uid()
        and ca.member_id = member_workout_plans.member_id
        and ca.active = true
    )
  )
  with check (
    exists (
      select 1 from public.coach_assignments ca
      where ca.coach_id = auth.uid()
        and ca.member_id = member_workout_plans.member_id
        and ca.active = true
    )
  );

drop policy if exists "Admins view all member workout plans" on public.member_workout_plans;
create policy "Admins view all member workout plans"
  on public.member_workout_plans for select to authenticated
  using (
    exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'admin'
    )
  );

-- Enable Realtime on coach_assignments & member_workout_plans
do $$
begin
  alter publication supabase_realtime add table public.coach_assignments;
exception when duplicate_object then null;
end $$;

do $$
begin
  alter publication supabase_realtime add table public.member_workout_plans;
exception when duplicate_object then null;
end $$;
