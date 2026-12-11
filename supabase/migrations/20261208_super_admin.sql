-- Unit 45 Super Admin Portal Schema & RLS
-- Supports remote app config (maintenance mode, feature flags, min version),
-- promo banners/ads, promo notifications, support tickets, and error logs.

-- Allow 'super_admin' role on public.profiles
alter table public.profiles
  drop constraint if exists profiles_role_check;
alter table public.profiles
  add constraint profiles_role_check
  check (role in ('member', 'trainer', 'admin', 'super_admin'));

alter table public.profiles
  add column if not exists suspended boolean not null default false;

-- 1. Remote App Config (maintenance_mode, min_app_version, feature_flags)
create table if not exists public.app_config (
  key text primary key,
  value jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

insert into public.app_config (key, value) values
  ('maintenance_mode', '{"enabled": false, "message": "Unit 45 is undergoing scheduled maintenance. Back shortly!"}'::jsonb),
  ('min_app_version', '{"version": "1.0.0"}'::jsonb),
  ('feature_flags', '{"inbody": true, "community": true, "payments": true, "ai_coach": true}'::jsonb)
on conflict (key) do nothing;

alter table public.app_config enable row level security;

drop policy if exists "Anyone authenticated can read app_config" on public.app_config;
create policy "Anyone authenticated can read app_config"
  on public.app_config for select to authenticated
  using (true);

drop policy if exists "Super admin manages app_config" on public.app_config;
create policy "Super admin manages app_config"
  on public.app_config for all to authenticated
  using (
    exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'super_admin')
  )
  with check (
    exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'super_admin')
  );

-- 2. In-App Ads / Promo Banners
create table if not exists public.promo_banners (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  subtitle text not null default '',
  image_url text not null default '',
  cta_url text not null default '',
  target_branch text not null default 'All',
  active boolean not null default true,
  starts_at timestamptz,
  ends_at timestamptz,
  created_at timestamptz not null default now()
);

alter table public.promo_banners enable row level security;

drop policy if exists "Authenticated read active promo_banners" on public.promo_banners;
create policy "Authenticated read active promo_banners"
  on public.promo_banners for select to authenticated
  using (active = true or exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'super_admin'));

drop policy if exists "Super admin manages promo_banners" on public.promo_banners;
create policy "Super admin manages promo_banners"
  on public.promo_banners for all to authenticated
  using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'super_admin'))
  with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'super_admin'));

-- 3. Promo Notifications
create table if not exists public.promo_notifications (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  body text not null default '',
  target_branch text not null default 'All',
  created_at timestamptz not null default now()
);

alter table public.promo_notifications enable row level security;

drop policy if exists "Authenticated read promo_notifications" on public.promo_notifications;
create policy "Authenticated read promo_notifications"
  on public.promo_notifications for select to authenticated
  using (true);

drop policy if exists "Super admin manages promo_notifications" on public.promo_notifications;
create policy "Super admin manages promo_notifications"
  on public.promo_notifications for all to authenticated
  using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'super_admin'))
  with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'super_admin'));

-- 4. Support Tickets
create table if not exists public.support_tickets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  user_email text not null default '',
  subject text not null,
  message text not null,
  status text not null default 'open' check (status in ('open', 'in_progress', 'resolved')),
  admin_reply text not null default '',
  created_at timestamptz not null default now()
);

alter table public.support_tickets enable row level security;

drop policy if exists "Users create and view own support_tickets" on public.support_tickets;
create policy "Users create and view own support_tickets"
  on public.support_tickets for select to authenticated
  using (user_id = auth.uid() or exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'super_admin'));

drop policy if exists "Users insert own support_tickets" on public.support_tickets;
create policy "Users insert own support_tickets"
  on public.support_tickets for insert to authenticated
  with check (user_id = auth.uid());

drop policy if exists "Super admin updates support_tickets" on public.support_tickets;
create policy "Super admin updates support_tickets"
  on public.support_tickets for update to authenticated
  using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'super_admin'));

-- 5. App Error Logs
create table if not exists public.app_error_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  screen text not null default '',
  error_message text not null,
  stack_trace text not null default '',
  platform text not null default '',
  resolved boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.app_error_logs enable row level security;

drop policy if exists "Authenticated insert app_error_logs" on public.app_error_logs;
create policy "Authenticated insert app_error_logs"
  on public.app_error_logs for insert to authenticated
  with check (true);

drop policy if exists "Super admin manages app_error_logs" on public.app_error_logs;
create policy "Super admin manages app_error_logs"
  on public.app_error_logs for all to authenticated
  using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'super_admin'));
