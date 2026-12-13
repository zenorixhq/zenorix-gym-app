-- 1. Backfill public.profiles for any existing auth.users missing a profile row
insert into public.profiles (id, email, full_name, role, phone)
select
  u.id,
  u.email,
  coalesce(u.raw_user_meta_data->>'full_name', split_part(u.email, '@', 1)),
  case
    when lower(u.raw_user_meta_data->>'role') in ('trainer', 'admin', 'member')
      then lower(u.raw_user_meta_data->>'role')
    else 'member'
  end,
  coalesce(u.raw_user_meta_data->>'phone', '')
from auth.users u
on conflict (id) do update
set
  email = excluded.email,
  full_name = coalesce(nullif(public.profiles.full_name, ''), excluded.full_name),
  role = coalesce(nullif(public.profiles.role, ''), excluded.role);

-- 2. Auto-create profile row on every new auth.users signup
create or replace function public.handle_new_user_profile()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, email, full_name, role, phone)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data->>'full_name', split_part(new.email, '@', 1)),
    case
      when lower(new.raw_user_meta_data->>'role') in ('trainer', 'admin', 'member')
        then lower(new.raw_user_meta_data->>'role')
      else 'member'
    end,
    coalesce(new.raw_user_meta_data->>'phone', '')
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_profile on auth.users;
create trigger on_auth_user_created_profile
  after insert on auth.users
  for each row execute procedure public.handle_new_user_profile();

-- 3. Allow authenticated users (Admin/Coach) to read all profiles
alter table public.profiles enable row level security;
drop policy if exists "Allow authenticated read all profiles" on public.profiles;
create policy "Allow authenticated read all profiles"
  on public.profiles for select
  to authenticated
  using (true);
