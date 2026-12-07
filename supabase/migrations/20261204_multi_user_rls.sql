-- Unit 45 Multi-User Production Schema & Row-Level Security (Phase 2)

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  phone text not null default '',
  role text not null default 'member' check (role in ('member', 'trainer', 'admin')),
  gym_branch text not null default 'Vyttila',
  avatar_url text not null default '',
  created_at timestamptz not null default now()
);

create table if not exists public.coach_assignments (
  id uuid primary key default gen_random_uuid(),
  coach_id uuid not null references auth.users(id) on delete cascade,
  member_id uuid not null references auth.users(id) on delete cascade,
  branch text not null default 'Vyttila',
  active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (coach_id, member_id)
);

create table if not exists public.custom_routines (
  id text primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  category text not null default 'Custom',
  exercises jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.coach_assignments enable row level security;
alter table public.custom_routines enable row level security;

drop policy if exists "Users can read own profile" on public.profiles;
create policy "Users can read own profile"
  on public.profiles for select to authenticated
  using (id = auth.uid());

drop policy if exists "Users can update own profile" on public.profiles;
create policy "Users can update own profile"
  on public.profiles for update to authenticated
  using (id = auth.uid());

drop policy if exists "Members manage own routines" on public.custom_routines;
create policy "Members manage own routines"
  on public.custom_routines for all to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());
