-- Connect public.member_enrollments <-> public.profiles <-> Client Profile & Admin Panel
-- Safe to run multiple times (idempotent)

-- 0. Remove stray admin row if auto-inserted before role='admin' was set
delete from public.member_enrollments me
using public.profiles p
where me.user_id = p.id
  and lower(coalesce(p.role, '')) in ('admin', 'super_admin', 'trainer', 'coach');

-- 1. Link any existing unlinked member_enrollments to matching public.profiles by email or last-10 phone
update public.member_enrollments me
set user_id = p.id
from public.profiles p
where me.user_id is null
  and (
    (me.email <> '' and lower(trim(p.email)) = lower(trim(me.email)))
    or (
      length(me.phone_normalized) = 10
      and right(regexp_replace(coalesce(p.phone, ''), '\D', '', 'g'), 10) = me.phone_normalized
    )
  );

-- 2. Add foreign key from member_enrollments.user_id -> public.profiles(id)
-- First clear any orphan user_id not in public.profiles so the FK always succeeds cleanly
update public.member_enrollments me
set user_id = null
where me.user_id is not null
  and not exists (
    select 1 from public.profiles p where p.id = me.user_id
  );

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'fk_member_enrollments_profile'
  ) then
    alter table public.member_enrollments
      add constraint fk_member_enrollments_profile
      foreign key (user_id) references public.profiles(id)
      on delete set null;
  end if;
end $$;

-- 3. Bidirectional BEFORE INSERT/UPDATE trigger on member_enrollments:
-- Automatically attaches user_id from public.profiles if matching email or 10-digit phone exists
create or replace function public.auto_attach_profile_to_enrollment()
returns trigger
language plpgsql
security definer set search_path = public
as $$
declare
  norm_email text := lower(trim(coalesce(new.email, '')));
  norm_phone text := right(regexp_replace(coalesce(new.phone, ''), '\D', '', 'g'), 10);
  matched_uid uuid;
begin
  if new.user_id is null then
    select p.id into matched_uid
    from public.profiles p
    where (norm_email <> '' and lower(trim(p.email)) = norm_email)
       or (length(norm_phone) = 10 and right(regexp_replace(coalesce(p.phone, ''), '\D', '', 'g'), 10) = norm_phone)
    limit 1;

    if matched_uid is not null then
      new.user_id := matched_uid;
    end if;
  end if;

  return new;
end;
$$;

drop trigger if exists trg_auto_attach_profile_to_enrollment on public.member_enrollments;
create trigger trg_auto_attach_profile_to_enrollment
  before insert or update of email, phone, user_id on public.member_enrollments
  for each row execute procedure public.auto_attach_profile_to_enrollment();

-- 4. RPC callable by authenticated members on login or profile edit to claim/link their enrollment
create or replace function public.claim_my_enrollment()
returns setof public.member_enrollments
language plpgsql
security definer set search_path = public
as $$
declare
  uid uuid := auth.uid();
  u_email text;
  u_phone text;
  norm_phone text;
begin
  if uid is null then
    return;
  end if;

  select
    lower(trim(coalesce(p.email, auth.jwt()->>'email', ''))),
    coalesce(p.phone, '')
  into u_email, u_phone
  from public.profiles p
  where p.id = uid;

  u_email := coalesce(u_email, lower(trim(coalesce(auth.jwt()->>'email', ''))));
  norm_phone := right(regexp_replace(coalesce(u_phone, ''), '\D', '', 'g'), 10);

  update public.member_enrollments
  set user_id = uid
  where user_id is null
    and (
      (u_email <> '' and lower(trim(email)) = u_email)
      or (length(norm_phone) = 10 and phone_normalized = norm_phone)
    );

  return query
  select *
  from public.member_enrollments
  where user_id = uid
  order by created_at desc
  limit 5;
end;
$$;

grant execute on function public.claim_my_enrollment() to authenticated;

-- 5. Ensure every member/client profile without any enrollment row is also visible & connected
-- (Creates an Active or Pending enrollment link only if they have none? Actually keep them un-duplicated:
--  profiles without an enrollment row appear in Admin Panel as Active directly from public.profiles!)
