-- =============================================================================
-- 0024_colleges.sql
--
-- الكليات بقت مرجع حقيقي لليوزر، والساين اب (اللي لسه مش مسجّل = anon) يقدر
-- يقراها عشان البيكر.
--
-- اللي بيحصل:
--   1. colleges.is_active — الكلية من غير مواد متتقدرش تتسجل عليها. الحاسبات
--      active، برج العرب inactive لحد ما يكون ليها محتوى.
--   2. users.college_id — FK على colleges. مفيش university (النص الحر) خلاص:
--      العمود اتحذف، والاسم الحقيقي بييجي من colleges.name.
--   3. قراءة colleges لـ anon (زي characters) عشان فيتشر الساين اب تشتغل قبل
--      اللوجين.
--   4. grant insert (college_id) لليوزر المسجّل (لحظة الساين اب بعد signUp).
--
-- مفيش default على college_id عن قصد: الساين اب لازم يبعت الكلية المختارة.
-- الجدول فاضي دلوقتي فمفيش صفوف محتاجة with backfill.
-- =============================================================================

-- ── 1. is_active + الكليات الحالية ─────────────────────────────────────────
alter table public.colleges
  add column if not exists is_active boolean not null default false;

update public.colleges
   set name      = 'حاسبات وعلوم البيانات',
       is_active = true
 where id = 'c0000000-0000-4000-8000-000000000001';

insert into public.colleges (id, name, is_active) values
  ('c0000000-0000-4000-8000-000000000002', 'برج العرب التكنولوجية', false)
on conflict (id) do nothing;

-- ── 2. users.college_id ────────────────────────────────────────────────────
-- not null + FK: اليوزر لازم يكون تابع لكلية موجودة. مفيش default — القيمة
-- بتيجي من الساين اب.
alter table public.users
  add column if not exists college_id uuid;

-- احتياط لو فيه صفوف قديمة: الكل على الحاسبات (الكلية الوحيدة اللي ليها محتوى).
update public.users
   set college_id = 'c0000000-0000-4000-8000-000000000001'
 where college_id is null;

alter table public.users
  alter column college_id set not null;

alter table public.users
  drop constraint if exists users_college_id_fkey;

alter table public.users
  add constraint users_college_id_fkey
  foreign key (college_id) references public.colleges (id);

-- فلترة المواد + ترتيب الدفعة بيفلتروا بالعمود ده.
create index if not exists users_college_id_idx
  on public.users (college_id);

-- ── 3. شيل university ──────────────────────────────────────────────────────
-- الاسم الحقيقي هو colleges.name. أي grant على العمود بيتمسح معاه أوتوماتيك.
alter table public.users
  drop column if exists university;

-- ── 4. colleges للمُسجّل وغير المُسجّل ─────────────────────────────────────
-- البيكر شغال والساين اب لسه مش مسجّل: من غير ده الـ select بيرجع فاضي.
grant select on public.colleges to anon;

drop policy if exists "Users read colleges" on public.colleges;
create policy "Anyone can read colleges" on public.colleges
  for select to anon, authenticated using (true);

-- ── 5. الساين اب يبعت college_id ───────────────────────────────────────────
-- الـ 7 أعمدة القدامى + college_id. من غير university (اتحذف).
grant insert (college_id) on public.users to authenticated;
