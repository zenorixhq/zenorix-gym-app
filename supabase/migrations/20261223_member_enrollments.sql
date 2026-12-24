-- Unit 45 Member Management Sheet integration
-- Dedicated table for front-desk enrollments (works before a member signs up in the app)

create table if not exists public.member_enrollments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  member_name text not null,
  phone text not null default '',
  phone_normalized text generated always as (right(regexp_replace(phone, '\D', '', 'g'), 10)) stored,
  email text not null default '',
  package_type text not null default 'Monthly',
  admission_date date,
  joining_date date,
  expiry_date date,
  trainer_name text not null default '',
  executive_name text not null default '',
  freeze_days integer not null default 0 check (freeze_days >= 0),
  freeze_start_date date,
  freeze_end_date date,
  gym_branch text not null default 'Vyttila',
  is_joint boolean not null default false,
  notes text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_member_enrollments_user_id on public.member_enrollments(user_id);
create index if not exists idx_member_enrollments_email_lower on public.member_enrollments(lower(email));
create index if not exists idx_member_enrollments_phone_norm on public.member_enrollments(phone_normalized);
create index if not exists idx_member_enrollments_expiry_date on public.member_enrollments(expiry_date);

-- Auto-update updated_at
create or replace function public.touch_member_enrollments_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_member_enrollments_updated_at on public.member_enrollments;
create trigger trg_member_enrollments_updated_at
  before update on public.member_enrollments
  for each row execute procedure public.touch_member_enrollments_updated_at();

-- Auto-link existing enrollment row OR insert a new row for every new member signup
create or replace function public.link_member_enrollment_on_profile()
returns trigger
language plpgsql
security definer set search_path = public
as $$
declare
  norm_phone text := right(regexp_replace(coalesce(new.phone, ''), '\D', '', 'g'), 10);
  norm_email text := lower(trim(coalesce(new.email, '')));
  linked_count integer := 0;
  is_member boolean := lower(coalesce(new.role, 'member')) in ('member', 'client', '');
begin
  -- 1. Try linking to an existing pre-registered sheet row (by email or last-10 phone)
  update public.member_enrollments
  set user_id = new.id
  where user_id is null
    and (
      (norm_email <> '' and lower(trim(email)) = norm_email)
      or (length(norm_phone) = 10 and phone_normalized = norm_phone)
    );
  get diagnostics linked_count = row_count;

  -- 2. If no matching row exists and user is a member, auto-add them to the sheet
  if linked_count = 0 and is_member then
    if not exists (
      select 1 from public.member_enrollments where user_id = new.id
    ) then
      insert into public.member_enrollments (
        user_id,
        member_name,
        phone,
        email,
        package_type,
        admission_date,
        joining_date,
        expiry_date,
        gym_branch,
        notes
      )
      values (
        new.id,
        coalesce(nullif(trim(new.full_name), ''), nullif(split_part(coalesce(new.email, ''), '@', 1), ''), 'New Member'),
        coalesce(new.phone, ''),
        norm_email,
        'Pending Assignment',
        current_date,
        null,
        null,
        coalesce(nullif(trim(to_jsonb(new)->>'gym_branch'), ''), 'Vyttila'),
        'Auto-added from app signup'
      );
    end if;
  end if;

  return new;
end;
$$;

drop trigger if exists trg_link_member_enrollment_on_profile on public.profiles;
create trigger trg_link_member_enrollment_on_profile
  after insert or update of email, phone on public.profiles
  for each row execute procedure public.link_member_enrollment_on_profile();

-- Row Level Security
alter table public.member_enrollments enable row level security;

drop policy if exists "Members read own enrollment" on public.member_enrollments;
create policy "Members read own enrollment"
  on public.member_enrollments for select
  to authenticated
  using (user_id = auth.uid());

drop policy if exists "Staff read all enrollments" on public.member_enrollments;
create policy "Staff read all enrollments"
  on public.member_enrollments for select
  to authenticated
  using (
    exists (
      select 1 from public.profiles p
      where p.id = auth.uid()
        and lower(coalesce(p.role, '')) in ('admin', 'super_admin', 'trainer', 'coach')
    )
  );

drop policy if exists "Admins manage enrollments" on public.member_enrollments;
create policy "Admins manage enrollments"
  on public.member_enrollments for all
  to authenticated
  using (
    exists (
      select 1 from public.profiles p
      where p.id = auth.uid()
        and lower(coalesce(p.role, '')) in ('admin', 'super_admin')
    )
  )
  with check (
    exists (
      select 1 from public.profiles p
      where p.id = auth.uid()
        and lower(coalesce(p.role, '')) in ('admin', 'super_admin')
    )
  );
