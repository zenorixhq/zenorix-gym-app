-- Fix public.profiles signup trigger, RLS policies, and backfill missing auth.users rows

-- 1. Ensure 'member', 'trainer', 'admin', 'super_admin' are allowed
alter table public.profiles
  drop constraint if exists profiles_role_check;
alter table public.profiles
  add constraint profiles_role_check
  check (role in ('member', 'trainer', 'admin', 'super_admin'));

-- 2. Ensure RLS insert policy exists for authenticated users
alter table public.profiles enable row level security;

drop policy if exists "Users can insert own profile" on public.profiles;
create policy "Users can insert own profile"
  on public.profiles for insert
  to authenticated
  with check (id = auth.uid());

-- 3. Update auth.users trigger to populate full profile fields reliably (even before email confirmation)
create or replace function public.handle_new_user_profile()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, email, full_name, role, phone, gym_branch, avatar_url)
  values (
    new.id,
    coalesce(new.email, ''),
    coalesce(nullif(trim(new.raw_user_meta_data->>'full_name'), ''), split_part(coalesce(new.email, ''), '@', 1)),
    case
      when lower(coalesce(new.raw_user_meta_data->>'role', '')) in ('trainer', 'coach') then 'trainer'
      when lower(coalesce(new.raw_user_meta_data->>'role', '')) in ('admin', 'super_admin')
        then lower(new.raw_user_meta_data->>'role')
      else 'member'
    end,
    coalesce(new.phone, new.raw_user_meta_data->>'phone', ''),
    coalesce(nullif(trim(new.raw_user_meta_data->>'gym_branch'), ''), 'Vyttila'),
    coalesce(new.raw_user_meta_data->>'avatar_url', '')
  )
  on conflict (id) do update
  set
    email = coalesce(nullif(excluded.email, ''), public.profiles.email),
    full_name = coalesce(nullif(public.profiles.full_name, ''), excluded.full_name),
    phone = coalesce(nullif(public.profiles.phone, ''), excluded.phone),
    gym_branch = coalesce(nullif(public.profiles.gym_branch, ''), excluded.gym_branch);
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_profile on auth.users;
create trigger on_auth_user_created_profile
  after insert on auth.users
  for each row execute procedure public.handle_new_user_profile();

-- 4. Backfill any existing auth.users missing a row in public.profiles
insert into public.profiles (id, email, full_name, role, phone, gym_branch)
select
  u.id,
  coalesce(u.email, ''),
  coalesce(nullif(trim(u.raw_user_meta_data->>'full_name'), ''), split_part(coalesce(u.email, ''), '@', 1)),
  case
    when lower(coalesce(u.raw_user_meta_data->>'role', '')) in ('trainer', 'coach') then 'trainer'
    when lower(coalesce(u.raw_user_meta_data->>'role', '')) in ('admin', 'super_admin')
      then lower(u.raw_user_meta_data->>'role')
    else 'member'
  end,
  coalesce(u.phone, u.raw_user_meta_data->>'phone', ''),
  coalesce(nullif(trim(u.raw_user_meta_data->>'gym_branch'), ''), 'Vyttila')
from auth.users u
on conflict (id) do update
set
  email = coalesce(nullif(excluded.email, ''), public.profiles.email),
  full_name = coalesce(nullif(public.profiles.full_name, ''), excluded.full_name);
