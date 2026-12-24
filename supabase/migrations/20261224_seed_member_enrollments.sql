-- Seed Unit 45 member_enrollments from the member management sheet (viable data only)
-- Cleans:
--   - NANDHANA: truncated Excel phone (4.47385E+11) -> '' and invalid DOE (01-03-2026 < DOJ) -> NULL
--   - MRGHA: placeholder email ('.') -> ''
--   - INDARAJITH&ARCHANA: typo 'OFFEER' -> 'OFFER'
-- Safe to run multiple times (skips rows that already exist by member_name + admission_date)

insert into public.member_enrollments (
  member_name,
  phone,
  email,
  package_type,
  admission_date,
  joining_date,
  expiry_date,
  trainer_name,
  executive_name,
  freeze_days,
  is_joint,
  gym_branch
)
select
  v.member_name,
  v.phone,
  v.email,
  v.package_type,
  v.admission_date::date,
  v.joining_date::date,
  v.expiry_date::date,
  v.trainer_name,
  v.executive_name,
  v.freeze_days,
  v.is_joint,
  'Vyttila'
from (
  values
    ('NANDHANA', '', '', '3 M GYM', '2026-12-01', '2026-12-01', null, '', 'GILRAJ', 0, false),
    ('DR ROCKY & AISHWARYA', '8138032748', 'rockyomdr@gmail.com', '13 M GYM EACH', '2026-12-01', null, null, '', 'FATHIMA & ARJUN B', 0, true),
    ('MANU SASIDHARAN', '9539914814', '', '12 M GYM + 3M ELITE PT', '2026-12-01', null, null, 'PRABHUL', 'ARYA', 0, false),
    ('ADHISH JEES', '8075556384', 'adhisk.k.jees@gmail.com', '12 M GYM', '2026-12-01', null, null, '', 'THOUFEEK', 0, false),
    ('VISHNU PRASAD', '9538767497', '', '12 M GYM + 3M STANDARD PT', '2026-12-02', null, null, 'ANAS', 'SAFA', 0, false),
    ('ROHITH N', '8943669375', 'rohithnammily@gmail.com', '12 M GYM', '2026-12-02', null, null, '', 'FATHIMA', 0, false),
    ('CLINCE', '9645291489', 'clinceantony1390@gmail.com', '3 M GYM', '2026-12-03', null, null, '', 'SANJAI', 0, false),
    ('AKHIL K JAYAKUMAR', '8921079609', '', '1 M GYM', '2026-12-03', null, null, '', 'AJEESH', 0, false),
    ('OXONA', '9995499799', 'kottnisoxona@gmail.com', '1 M GYM', '2026-12-04', null, null, '', 'ADITHYA', 0, false),
    ('ASWIN ANOOPDAS', '8606479792', 'ashwinanoopdas003@gmail.com', '1 M GYM', '2026-12-05', '2026-12-05', '2027-01-04', '', 'ARJUN B', 0, false),
    ('SAJITH', '8136863375', 'sajithnsvkm@gmail.com', '3 M GYM', '2026-12-07', null, null, '', 'MALAVIKA', 0, false),
    ('YADHU', '9746381622', 'yadhukrishnantcr@gmail.com', '3 M GYM', '2026-12-07', null, null, '', 'MALAVIKA', 0, false),
    ('DHRUV SANJAY', '9539940404', 'dhruvvsanjayy@gmail.com', '1 M GYM', '2026-12-07', '2026-12-07', '2027-01-06', '', 'ARJUN B', 0, false),
    ('AKHIL', '7907304909', 'akhilvattachira@gmail.com', '3 M GYM + 3M PT', '2026-12-09', null, null, 'KASI', 'ABHIRAMI', 0, false),
    ('LATHA', '9847290604', 'jailath@gmail.com', '12 M GYM', '2026-12-09', null, null, '', 'ADITHYA', 0, false),
    ('KRIPASH', '8281301118', 'kripash22@gmail.com', '12 M GYM', '2026-12-09', null, null, '', 'SANDHYA', 19, false),
    ('FARHANA SHEREEN', '8281357847', 'sherinfarhana586@gmail.com', '6 M GYM + 3M ELITE PT', '2026-12-10', null, null, '', 'ARYA', 0, false),
    ('SATHYAJITH', '8848653823', 'kinggamer21436587@gmail.com', '12 M GYM', '2026-12-10', '2026-12-10', '2027-12-09', '', 'JEEVAN', 0, false),
    ('DR ANTONY', '7012642855', 'antonyroy@gmail.com', '3M GYM', '2026-12-10', '2026-12-10', '2027-03-10', '', 'ADITHYA', 0, false),
    ('SURIYAN', '7994015745', '', '1 M GYM', '2026-12-10', '2026-12-15', '2027-01-14', '', 'ASHBIN', 0, false),
    ('SHAMLA', '9656540385', '', '3 M GYM + PT', '2026-12-12', null, null, '', 'ARJUN P V', 0, false),
    ('JACOB', '7356136064', '', '1 M ELITE PT (XMAS OFFER)', '2026-12-14', '2026-12-14', '2027-01-13', 'SANJAI', 'ARYA', 0, false),
    ('SINAN FRANCIS', '7403038272', 'sinan0072@gmail.com', '12 M GYM', '2026-12-14', '2026-12-15', '2027-12-14', '', 'ARYA', 0, false),
    ('NMAMEETHA', '9846047398', 'gijo.09072@gmail.com', '12 M GYM', '2026-12-14', '2026-12-15', '2027-12-14', '', 'ARYA', 0, false),
    ('MIDHUN', '9633112680', 'midhunmizraofficial@gmail.com', '12 M GYM + 3M ELITE PT', '2026-12-15', '2026-12-15', '2027-12-14', 'GILRAJ', 'ARYA', 0, false),
    ('MANO NARAYAN', '9995234069', 'manuisland@gmail.com', '12 M GYM', '2026-12-15', null, null, '', 'ARYA', 0, false),
    ('ARAVIND ANIL KUMAR', '8075394781', 'aravindkanilkumar@gmail.com', '1 M GYM', '2026-12-15', null, null, '', 'KASI', 0, false),
    ('CHAITHANYA', '9496353085', 'contactchaithany@gmail.com', '1M GYM + 1M PT', '2026-12-16', null, null, 'SAFA', 'AJEESH', 0, false),
    ('AKHIL P K', '8075045964', 'akhilbhavathan993@gmail.com', '13 MONTH GYM', '2026-12-16', null, null, '', 'ARJUN B', 0, false),
    ('INDARAJITH&ARCHANA', '7510372873', '', '3M ELITE PT EACH (XMAS OFFER)', '2026-12-16', '2026-12-18', '2027-03-17', 'KASI', 'ARYA', 0, true),
    ('ABDULLA K LATHEEF', '8714117436', 'abdullalatheef76@gmail.com', '5 MONTHS GYM + 3M ELITE PT', '2026-12-21', null, null, '', 'ARYA', 0, false),
    ('MRGHA', '9846175920', '', '3 MONTH GYM', '2026-12-21', '2026-12-21', '2027-03-20', 'FREELANCE', 'THOUFEEK', 0, false),
    ('DEEPESH', '9995238547', '', '12 MONTHS GYM', '2026-12-21', '2026-12-21', '2027-12-20', 'FREELANCE', 'THOUFEEK', 0, false),
    ('GOKUL RAJ', '9605412368', 'gokulrajonline@gmail.com', '12 MONTHS GYM', '2026-12-21', '2026-12-21', '2027-12-20', 'FREELANCE', 'THOUFEEK', 0, false),
    ('NILIN', '99956211746', 'nilinneelu@gmail.com', '12 MONTHS GYM', '2026-12-21', '2026-12-21', '2027-12-20', 'FREELANCE', 'THOUFEEK', 0, false)
) as v(member_name, phone, email, package_type, admission_date, joining_date, expiry_date, trainer_name, executive_name, freeze_days, is_joint)
where not exists (
  select 1 from public.member_enrollments me
  where upper(me.member_name) = upper(v.member_name)
    and me.admission_date = v.admission_date::date
);

-- Link any already-signed-up auth profiles matching email or last-10 phone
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
