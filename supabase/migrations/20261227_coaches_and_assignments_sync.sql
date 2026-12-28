-- Enable multi-user visibility for coaches, new member signups, and trainer assignments
-- Safe to run multiple times (idempotent)

-- 1. Helper function to check if current user is admin or super_admin (avoids RLS recursion)
create or replace function public.is_admin_or_super_admin()
returns boolean
language sql
security definer
stable
set search_path = public
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = auth.uid()
      and lower(coalesce(p.role, '')) in ('admin', 'super_admin')
  );
$$;

-- 2. Allow all authenticated users (including members) to view coach/trainer profiles
alter table public.profiles enable row level security;

drop policy if exists "Authenticated users can view trainer profiles" on public.profiles;
create policy "Authenticated users can view trainer profiles"
  on public.profiles for select to authenticated
  using (lower(coalesce(role, '')) in ('trainer', 'coach'));

drop policy if exists "Admins can view all profiles" on public.profiles;
create policy "Admins can view all profiles"
  on public.profiles for select to authenticated
  using (public.is_admin_or_super_admin());

drop policy if exists "Admins can update all profiles" on public.profiles;
create policy "Admins can update all profiles"
  on public.profiles for update to authenticated
  using (public.is_admin_or_super_admin());

-- 3. Allow authenticated users to view invited_coaches so newly added coaches appear in Trainers & Classes
alter table public.invited_coaches enable row level security;

drop policy if exists "Authenticated users can view invited coaches" on public.invited_coaches;
create policy "Authenticated users can view invited coaches"
  on public.invited_coaches for select to authenticated
  using (true);

drop policy if exists "Admins manage invited coaches" on public.invited_coaches;
create policy "Admins manage invited coaches"
  on public.invited_coaches for all to authenticated
  using (public.is_admin_or_super_admin())
  with check (public.is_admin_or_super_admin());

-- 4. Ensure admins & super_admins can manage all coach_assignments and members can read their own
alter table public.coach_assignments enable row level security;

drop policy if exists "Admins manage all coach assignments" on public.coach_assignments;
create policy "Admins manage all coach assignments"
  on public.coach_assignments for all to authenticated
  using (public.is_admin_or_super_admin())
  with check (public.is_admin_or_super_admin());

drop policy if exists "Members read own coach assignment" on public.coach_assignments;
create policy "Members read own coach assignment"
  on public.coach_assignments for select to authenticated
  using (
    member_id = auth.uid()
    or lower(coalesce(member_email, '')) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );

drop policy if exists "Trainers read their assigned clients" on public.coach_assignments;
create policy "Trainers read their assigned clients"
  on public.coach_assignments for select to authenticated
  using (
    active = true
    and (
      coach_id = auth.uid()
      or exists (
        select 1 from public.profiles p
        where p.id = auth.uid()
          and lower(coalesce(p.role, '')) in ('trainer', 'coach')
          and lower(trim(coalesce(p.full_name, ''))) = lower(trim(coalesce(coach_name, '')))
      )
    )
  );
