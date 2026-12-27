-- Enforce strict per-user privacy on public.meal_logs via Row-Level Security

create table if not exists public.meal_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  meal_type text not null default 'breakfast',
  food_name text not null default '',
  calories integer not null default 0,
  carbs double precision not null default 0,
  protein double precision not null default 0,
  fat double precision not null default 0,
  serving_size double precision not null default 1,
  serving_unit text not null default 'serving',
  image_url text not null default '',
  created_at timestamptz not null default now()
);

alter table public.meal_logs enable row level security;

drop policy if exists "Users read own meal logs" on public.meal_logs;
create policy "Users read own meal logs"
  on public.meal_logs for select
  to authenticated
  using (user_id = auth.uid());

drop policy if exists "Users insert own meal logs" on public.meal_logs;
create policy "Users insert own meal logs"
  on public.meal_logs for insert
  to authenticated
  with check (user_id = auth.uid());

drop policy if exists "Users update own meal logs" on public.meal_logs;
create policy "Users update own meal logs"
  on public.meal_logs for update
  to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

drop policy if exists "Users delete own meal logs" on public.meal_logs;
create policy "Users delete own meal logs"
  on public.meal_logs for delete
  to authenticated
  using (user_id = auth.uid());
