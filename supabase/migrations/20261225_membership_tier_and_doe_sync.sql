-- Unit 45 Membership Tier & Months-Based DOE Sync
-- Safe to run multiple times (idempotent)

-- 1. Extract primary/longest month count from package_type (e.g. '3 M GYM', '12 M GYM + 3M ELITE PT', '5 MONTHS GYM')
create or replace function public.parse_package_months(pkg text)
returns integer
language plpgsql
immutable
as $$
declare
  lower_pkg text := lower(coalesce(pkg, ''));
  m_match text[];
begin
  m_match := regexp_match(lower_pkg, '(\d+)\s*(?:m|month|months)\b');
  if m_match is not null and array_length(m_match, 1) >= 1 then
    return greatest(1, m_match[1]::integer);
  end if;

  if lower_pkg like '%annual%' or lower_pkg like '%year%' then
    return 12;
  elsif lower_pkg like '%quarter%' then
    return 3;
  elsif lower_pkg like '%month%' then
    return 1;
  end if;

  return 0;
end;
$$;

-- 2. Backfill DOE (expiry_date) for rows where DOJ is set and DOE is missing or invalid (< DOJ)
update public.member_enrollments
set expiry_date = (
  joining_date
  + make_interval(months => public.parse_package_months(package_type))
  - interval '1 day'
  + make_interval(days => coalesce(freeze_days, 0))
)::date
where joining_date is not null
  and public.parse_package_months(package_type) > 0
  and (expiry_date is null or expiry_date < joining_date);

-- 3. Auto-compute DOE on future inserts/updates when DOJ is set and DOE is NULL
create or replace function public.auto_compute_enrollment_doe()
returns trigger
language plpgsql
as $$
declare
  months_count integer;
begin
  if new.joining_date is not null and (new.expiry_date is null or new.expiry_date < new.joining_date) then
    months_count := public.parse_package_months(new.package_type);
    if months_count > 0 then
      new.expiry_date := (
        new.joining_date
        + make_interval(months => months_count)
        - interval '1 day'
        + make_interval(days => coalesce(new.freeze_days, 0))
      )::date;
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_auto_compute_enrollment_doe on public.member_enrollments;
create trigger trg_auto_compute_enrollment_doe
  before insert or update of joining_date, package_type, freeze_days, expiry_date
  on public.member_enrollments
  for each row execute procedure public.auto_compute_enrollment_doe();
