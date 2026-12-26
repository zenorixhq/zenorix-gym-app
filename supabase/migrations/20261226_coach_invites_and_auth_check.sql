-- Coach Invite Detection & Phone-to-Email Login Resolution
-- Safe to run multiple times (idempotent)

create table if not exists public.invited_coaches (
  email text primary key,
  full_name text not null default '',
  gym_branch text not null default 'Vyttila',
  invited_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);

alter table public.invited_coaches enable row level security;

drop policy if exists "Admins manage invited coaches" on public.invited_coaches;
create policy "Admins manage invited coaches"
  on public.invited_coaches for all
  to authenticated
  using (public.current_user_role() in ('admin', 'super_admin'))
  with check (public.current_user_role() in ('admin', 'super_admin'));

drop policy if exists "Coach reads own invite" on public.invited_coaches;
create policy "Coach reads own invite"
  on public.invited_coaches for select
  to authenticated
  using (lower(trim(email)) = lower(trim(coalesce(auth.jwt()->>'email', ''))));

-- Callable from SignupScreen before authentication to detect admin-invited coaches
create or replace function public.is_invited_coach(check_email text)
returns boolean
language sql
security definer
stable
set search_path = public
as $$
  select exists (
    select 1
    from public.invited_coaches
    where lower(trim(email)) = lower(trim(coalesce(check_email, '')))
  ) or exists (
    select 1
    from public.profiles
    where lower(trim(email)) = lower(trim(coalesce(check_email, '')))
      and lower(coalesce(role, '')) in ('trainer', 'coach')
  );
$$;

grant execute on function public.is_invited_coach(text) to anon, authenticated;

-- Callable from LoginScreen so existing members can sign in with 10-digit phone + password
create or replace function public.resolve_login_email_by_phone(phone_input text)
returns text
language plpgsql
security definer
stable
set search_path = public
as $$
declare
  norm_phone text := right(regexp_replace(coalesce(phone_input, ''), '\D', '', 'g'), 10);
  found_email text;
begin
  if length(norm_phone) < 10 then
    return null;
  end if;

  select nullif(trim(email), '') into found_email
  from public.profiles
  where right(regexp_replace(coalesce(phone, ''), '\D', '', 'g'), 10) = norm_phone
    and coalesce(email, '') <> ''
  limit 1;

  if found_email is null then
    select nullif(trim(email), '') into found_email
    from public.member_enrollments
    where phone_normalized = norm_phone
      and coalesce(email, '') <> ''
    limit 1;
  end if;

  return found_email;
end;
$$;

grant execute on function public.resolve_login_email_by_phone(text) to anon, authenticated;
