-- =============================================================================
-- baseline.sql
-- المحاضرة (Elmohadra) — Supabase project: deerdvdzrrxqceovbkkj
--
-- صورة طبق الأصل من الداتابيز الحية — آخر تحقق: 2026-11-30.
-- مفيش أي حاجة هنا "نية" أو "قرار لسه": لو الملف ده اختلف عن الحي، يبقى فيه drift.
-- أي تعديل جديد بيتكتب في supabase/migrations/ — مش هنا.
--
-- طريقة الاستخدام: على مشروع فاضي، شغّل الملف ده كله مرة واحدة في SQL Editor.
-- مش قابل للإعادة (مفيش IF NOT EXISTS) — لو محتاج تعيد، اعمل مشروع جديد.
-- محتوى المنهج مش هنا: شوف supabase/seed.sql.
-- =============================================================================


-- ---------------------------------------------------------------------------
-- CONTENT TABLES (المحتوى — للقراءة بس من العميل)
-- ---------------------------------------------------------------------------

create table public.colleges (
  id         uuid primary key default gen_random_uuid(),
  name       text not null,
  created_at timestamptz default now()
);

-- sort_order: ترتيب المواد داخل كل كلية (يبدأ من 1 لكل كلية مستقلة)
create table public.subjects (
  id            uuid primary key default gen_random_uuid(),
  title         text not null,
  academic_year integer not null,
  college_id    uuid references public.colleges (id),
  created_at    timestamptz default now(),
  sort_order    integer not null default 0
);

-- kind: 'chapter' = فصل عادي. 'final' = التحدي النهائي للمادة (مش فصل، مش يتعدّ).
-- sort_order: ترتيب الفصول داخل المادة.
-- win_condition_percentage: النسبة المطلوبة عشان اليوزر يعدّي الـ boss.
create table public.bosses (
  id                       uuid primary key default gen_random_uuid(),
  subject_id               uuid references public.subjects (id),
  title                    text not null,
  win_condition_percentage integer not null,
  created_at               timestamptz default now(),
  sort_order               integer not null default 0,
  kind                     text not null default 'chapter',
  constraint bosses_kind_check check (kind in ('chapter', 'final'))
);

comment on column public.bosses.kind is
  'chapter = a chapter of a subject (the boss at its end). '
  'final = the subject-wide challenge; it is not a chapter and must never be '
  'counted as one.';

-- battle_count: عدد المعارك اللي اتعملت على الملف ده (للعرض بس).
-- sort_order: ترتيب الملفات داخل الفصل — اليوزر يدرسهم بالترتيب.
create table public.files (
  id           uuid primary key default gen_random_uuid(),
  boss_id      uuid references public.bosses (id),
  file_title   text not null,
  file_source  text,
  battle_count integer default 0,
  created_at   timestamptz default now(),
  sort_order   integer not null default 0
);

-- answer: الإجابة الصح. مخبية من العميل — العميل بيقرا questions_public بس.
-- created_at: اتضاف في migrations/0001 — مراجعة المحتوى محتاجة تعرف السؤال اتكتب
--   إمتى. الأسئلة الستة القديمة كلها واخدة نفس الوقت (وقت تشغيل الـ migration)،
--   لأن مفيش تاريخ حقيقي ليها.
create table public.questions (
  id         uuid primary key default gen_random_uuid(),
  content    text not null,
  choices    jsonb not null,
  answer     text not null,
  type       text not null,
  subject_id uuid references public.subjects (id),
  "time"     integer not null,
  source     text,
  created_at timestamptz default now()
);

-- "order" محجوز في SQL، لازم يتقال بـ "order".
create table public.file_questions (
  id          uuid primary key default gen_random_uuid(),
  file_id     uuid references public.files (id),
  question_id uuid references public.questions (id),
  "order"     integer not null
);


-- ---------------------------------------------------------------------------
-- PEOPLE TABLES (الناس)
-- ---------------------------------------------------------------------------

-- id: العميل بيبعته = auth.uid() وقت التسجيل.
--   الـ default gen_random_uuid() موجود في الحي، لكنه فخ: لو التسجيل نسي يبعت
--   id، الصف بيتعمل بـ uuid عشوائي ومحدش يقدر يقراه بعد كده (auth.uid() = id
--   عمره ما هيبقى true). مسجّل في README §8 — مش اتغير هنا.
-- مفيش FK لـ auth.users عمداً: البروفايل بيعيش بعد الحساب (الحذف = ban + status='deleted').
-- status: 'active' | 'deleted'. التغيير بيتم من السيرفر بس (delete-account Edge Function).
-- last_seen_at: للـ streak system في الـ home screen (لسه ما اتبناش).
-- last_file_id: آخر ملف زاره اليوزر، للـ home screen والـ leaderboard (لسه ما اتبناش).
-- الأعمدة اللي السيرفر بس بيكتبها: level, xp, total_battles, won_battles,
--   defeat_battles, draw_battles, coins, status.
create table public.users (
  id             uuid primary key default gen_random_uuid(),
  name           text not null,
  nickname       text,
  email          text not null unique,
  university     text,
  academic_year  integer,
  level          integer default 1,
  xp             integer default 0,
  total_battles  integer default 0,
  won_battles    integer default 0,
  defeat_battles integer default 0,
  draw_battles   integer default 0,
  coins          integer default 0,
  avatar_key     text,
  created_at     timestamptz default now(),
  status         text default 'active',
  last_file_id   uuid,
  last_seen_at   timestamptz,
  constraint users_status_check check (status in ('active', 'deleted'))
);

-- key: هوية الشخصية — unique، والـ users.avatar_key بيشاور عليه.
-- level: مستوى الشخصية في اللعبة (مش مستوى اليوزر).
create table public.characters (
  id              uuid primary key default gen_random_uuid(),
  key             text not null unique,
  image_url       text default '',
  is_locked       boolean default true,
  coins_to_unlock bigint,
  level           smallint,
  created_at      timestamptz not null default now(),
  name_en         text default '',
  name_ar         text default '',
  title_en        text default '',
  title_ar        text default ''
);

-- FK على characters.key بعد ما اتعملت الجداول الاتنين.
alter table public.users
  add constraint users_avatar_key_fkey
  foreign key (avatar_key) references public.characters (key);

-- FK على files بعد ما اتعمل جدول files.
alter table public.users
  add constraint users_last_file_id_fkey
  foreign key (last_file_id) references public.files (id) on delete set null;


-- ---------------------------------------------------------------------------
-- PLAY TABLES (اللعب)
-- ---------------------------------------------------------------------------

-- status: 'in_progress' | 'completed' | 'expired'. الصف بيتعمل قبل اللعب،
--   فبيبدأ 'in_progress' (migrations/0007).
-- type: 'solo' | 'friend' (migrations/0006).
-- total_xp: مجموع XP اللاعبين — للعرض بس، مش بيحدد فايز.
create table public.battles (
  id          uuid primary key default gen_random_uuid(),
  player1_id  uuid references public.users (id),
  player2_id  uuid references public.users (id),
  file_id     uuid references public.files (id),
  status      text default 'in_progress',
  type        text,
  total_xp    integer default 0,
  player1_xp  integer default 0,
  player2_xp  integer default 0,
  created_by  uuid references public.users (id),
  created_at  timestamptz default now(),
  constraint battles_status_check check (status in ('in_progress', 'completed', 'expired')),
  constraint battles_type_check   check (type in ('solo', 'friend'))
);

create table public.battle_answers (
  id            uuid primary key default gen_random_uuid(),
  battle_id     uuid references public.battles (id),
  user_id       uuid references public.users (id),
  question_id   uuid references public.questions (id),
  chosen_answer text,
  time_taken    integer,
  is_correct    boolean
);

-- status: القيم هتتحدد بعد مراجعة ملفات التصميم. الـ default الحالي 'waiting'.
create table public.battle_rooms (
  id          uuid primary key default gen_random_uuid(),
  file_id     uuid references public.files (id),
  created_by  uuid references public.users (id),
  status      text default 'waiting',
  invite_code text unique,
  created_at  timestamptz default now()
);

-- status: القيم هتتحدد بعد مراجعة ملفات التصميم.
create table public.boss_attempts (
  id               uuid primary key default gen_random_uuid(),
  user_id          uuid references public.users (id),
  boss_id          uuid references public.bosses (id),
  score_percentage integer,
  status           text,
  xp_earned        integer default 0,
  created_at       timestamptz default now()
);

-- PK مركّب: اليوزر ما يقدرش يكمّل نفس الملف مرتين في السجل.
-- الكتابة من السيرفر بس (مفيش INSERT grant على العميل).
-- user_id → restrict: صفوف users عمرها ما بتتمسح، فلو حد حاول يمسح واحد عنده
--   تقدم، الداتابيز ترفض بدل ما تمسح البيانات بصمت (migrations/0004).
-- file_id → cascade: لو الملف نفسه اتمسح، التقدم المرتبط بيه مالوش معنى.
create table public.user_file_progress (
  user_id      uuid not null references public.users (id) on delete restrict,
  file_id      uuid not null references public.files (id) on delete cascade,
  completed_at timestamptz not null default now(),
  primary key (user_id, file_id)
);


-- ---------------------------------------------------------------------------
-- SOCIAL & STORE TABLES
-- ---------------------------------------------------------------------------

create table public.friendships (
  id          uuid primary key default gen_random_uuid(),
  sender_id   uuid references public.users (id),
  receiver_id uuid references public.users (id),
  status      text default 'pending',
  created_at  timestamptz default now()
);

create table public.store_categories (
  id         uuid primary key default gen_random_uuid(),
  name       text not null,
  created_at timestamptz default now()
);

create table public.store_items (
  id           uuid primary key default gen_random_uuid(),
  category_id  uuid references public.store_categories (id),
  item_title   text not null,
  type         text,
  price        integer not null,
  is_available boolean default true,
  created_at   timestamptz default now()
);

create table public.user_purchases (
  id             uuid primary key default gen_random_uuid(),
  user_id        uuid references public.users (id),
  item_id        uuid references public.store_items (id),
  purchase_price integer,
  created_at     timestamptz default now()
);


-- ---------------------------------------------------------------------------
-- LEDGER TABLES (سجلات المكافآت — صف واحد لكل مكافأة، السيرفر بس بيكتب)
--
-- unique (source_type, source_id) = نفس المحاولة ما بتتحسبش مرتين (migrations/0005).
--   مش بيمنع الإعادة: كل إعادة صف battles جديد، يعني source_id جديد.
--   source_type: 'solo' | 'friend' | 'boss'
--   source_id:   battles.id لو solo/friend · boss_attempts.id لو boss
-- ---------------------------------------------------------------------------

create table public.xp_history (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid references public.users (id),
  source_type text,
  source_id   uuid,
  xp_earned   integer,
  created_at  timestamptz default now(),
  constraint xp_history_source_unique unique (source_type, source_id)
);

create table public.coins_history (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid references public.users (id),
  source_type  text,
  source_id    uuid,
  coins_earned integer,
  earned_at    timestamptz default now(),
  constraint coins_history_source_unique unique (source_type, source_id)
);


-- =============================================================================
-- ROW LEVEL SECURITY
-- RLS بيتفعّل أوتوماتيك على أي جدول جديد عن طريق event trigger (ensure_rls).
-- لو شغّلت الملف ده على مشروع جديد مش فيه الـ trigger ده، شغّل الـ alter يدوياً.
-- =============================================================================

alter table public.colleges             enable row level security;
alter table public.subjects             enable row level security;
alter table public.bosses               enable row level security;
alter table public.files                enable row level security;
alter table public.questions            enable row level security;
alter table public.file_questions       enable row level security;
alter table public.users                enable row level security;
alter table public.characters           enable row level security;
alter table public.battles              enable row level security;
alter table public.battle_answers       enable row level security;
alter table public.battle_rooms         enable row level security;
alter table public.boss_attempts        enable row level security;
alter table public.user_file_progress   enable row level security;
alter table public.friendships          enable row level security;
alter table public.store_categories     enable row level security;
alter table public.store_items          enable row level security;
alter table public.user_purchases       enable row level security;
alter table public.xp_history           enable row level security;
alter table public.coins_history        enable row level security;


-- =============================================================================
-- GRANTS
-- Supabase مش بيدي قراءة أو كتابة أوتوماتيك للجداول الجديدة.
-- كل جدول محتاج grants صريحة.
-- =============================================================================

-- characters: anon يقرا عشان شاشة اختيار الشخصية بتشتغل قبل التسجيل.
grant select on public.characters to anon, authenticated;

-- users: القراءة للمسجلين بس.
--   anon كان معاه SELECT — بقايا من الداشبورد أيام check-email-exists. اتسحب في
--   migrations/0003: الدالة بقت بتشتغل بـ service_role، ومكانش فيه policy لـ anon
--   على الجدول (كل الـ policies على auth.uid()، و anon الـ uid بتاعه null)،
--   فكان بيرجع صفر صفوف دايمًا.
grant select on public.users to authenticated;

-- users INSERT: 7 أعمدة بس — السيرفر بيملى الباقي من الـ defaults.
revoke insert on public.users from authenticated;
grant insert (id, name, nickname, email, university, academic_year, avatar_key)
  on public.users to authenticated;

-- users UPDATE: 7 أعمدة بس — xp وcoins وlevel وstatus للسيرفر بس.
revoke update on public.users from authenticated;
grant update (name, nickname, university, academic_year, avatar_key, last_file_id, last_seen_at)
  on public.users to authenticated;

-- محتوى المنهج: قراءة للمسجلين بس.
-- questions غايبة عمداً — العميل بيقرا questions_public.
grant select on
  public.colleges,
  public.subjects,
  public.bosses,
  public.files,
  public.file_questions,
  public.store_categories,
  public.store_items,
  public.battles,
  public.battle_answers,
  public.battle_rooms,
  public.boss_attempts,
  public.friendships,
  public.user_purchases,
  public.xp_history,
  public.coins_history
to authenticated;

-- user_file_progress: قراءة بس من العميل. الكتابة من السيرفر بس.
grant select on public.user_file_progress to authenticated;


-- =============================================================================
-- POLICIES
-- =============================================================================

-- محتوى المنهج: أي مسجل يقرا كل الصفوف.
create policy "Users read colleges"         on public.colleges        for select to public using (auth.role() = 'authenticated');
create policy "Users read subjects"         on public.subjects        for select to public using (auth.role() = 'authenticated');
create policy "Users read bosses"           on public.bosses          for select to public using (auth.role() = 'authenticated');
create policy "Users read files"            on public.files           for select to public using (auth.role() = 'authenticated');
create policy "Users read file_questions"   on public.file_questions  for select to public using (auth.role() = 'authenticated');
-- ملحوظة: الـ policy دي موجودة في الحي لكن ميتة — مفيش SELECT grant على
-- questions، فمحدش بيوصلها. الحماية الحقيقية هي الـ view.
create policy "Users read questions"        on public.questions       for select to public using (auth.role() = 'authenticated');
create policy "Users read store_categories" on public.store_categories for select to public using (auth.role() = 'authenticated');
create policy "Users read store_items"      on public.store_items     for select to public using (auth.role() = 'authenticated');

-- characters: anon + authenticated (شاشة الاختيار قبل التسجيل).
create policy "characters_select" on public.characters
  for select to anon, authenticated using (true);

-- users: كل واحد يشوف ويعدّل صفه بس.
create policy "Users manage own profile" on public.users
  for all to public using (auth.uid() = id);

create policy "users_select_own" on public.users
  for select to authenticated using (auth.uid() = id);

-- اللعب: كل واحد يشوف ويعدّل صفوفه بس.
-- ملحوظة: سياسات "for all" دي غير قابلة للاستغلال حاليًا لأن مفيش أي
-- INSERT/UPDATE/DELETE grant على الجداول دي. لو اتضاف write grant يوم،
-- لازم تتحول لسياسة لكل عملية قبلها.
create policy "Users manage own battles"      on public.battles       for all to public using (auth.uid() = player1_id or auth.uid() = player2_id);
create policy "Users manage own battle_answers" on public.battle_answers for all to public using (auth.uid() = user_id);
create policy "Users manage own battle_rooms" on public.battle_rooms  for all to public using (auth.uid() = created_by);
create policy "Users manage own boss_attempts" on public.boss_attempts for all to public using (auth.uid() = user_id);

-- تقدم الطالب: قراءة بس.
create policy "Users read own file progress" on public.user_file_progress
  for select to authenticated using (auth.uid() = user_id);

-- اجتماعي وسجلات.
create policy "Users manage own friendships" on public.friendships    for all to public using (auth.uid() = sender_id or auth.uid() = receiver_id);
create policy "Users manage own purchases"   on public.user_purchases for all to public using (auth.uid() = user_id);
create policy "Users read own xp_history"   on public.xp_history     for select to public using (auth.uid() = user_id);
create policy "Users read own coins_history" on public.coins_history  for select to public using (auth.uid() = user_id);


-- =============================================================================
-- questions_public VIEW
-- العميل بيقرا السؤال من هنا بس — answer مش موجود.
-- =============================================================================

create or replace view public.questions_public as
select id, content, choices, type, subject_id, "time", source
from public.questions;

grant select on public.questions_public to authenticated;

revoke select on public.questions from authenticated;
revoke select on public.questions from anon;


-- =============================================================================
-- INDEXES
-- =============================================================================

-- bosses
create unique index bosses_one_final_per_subject_idx on public.bosses (subject_id) where kind = 'final';
create index bosses_subject_id_sort_order_idx        on public.bosses (subject_id, sort_order);
create index bosses_subject_id_kind_idx              on public.bosses (subject_id, kind);
create index bosses_subject_id_idx                   on public.bosses (subject_id);

-- files
create index files_boss_id_sort_order_idx on public.files (boss_id, sort_order);
create index files_boss_id_idx            on public.files (boss_id);

-- subjects
create index subjects_college_id_idx        on public.subjects (college_id);
-- الاسم مضلّل: "id" في الاسم، لكن العمودين فعلاً (academic_year, sort_order).
-- سايب الاسم زي ما هو في الحي عشان الملف يطابق.
create index subjects_id_sort_order_idx     on public.subjects (academic_year, sort_order);

-- questions
create index questions_subject_id_idx on public.questions (subject_id);

-- file_questions
create index file_questions_file_id_idx     on public.file_questions (file_id);
create index file_questions_question_id_idx on public.file_questions (question_id);

-- battles
create index battles_player1_id_idx on public.battles (player1_id);
create index battles_player2_id_idx on public.battles (player2_id);
create index battles_file_id_idx    on public.battles (file_id);
create index battles_created_by_idx on public.battles (created_by);

-- battle_answers
create index battle_answers_battle_id_idx   on public.battle_answers (battle_id);
create index battle_answers_user_id_idx     on public.battle_answers (user_id);
create index battle_answers_question_id_idx on public.battle_answers (question_id);

-- battle_rooms
create index battle_rooms_file_id_idx    on public.battle_rooms (file_id);
create index battle_rooms_created_by_idx on public.battle_rooms (created_by);

-- boss_attempts
create index boss_attempts_user_id_idx on public.boss_attempts (user_id);
create index boss_attempts_boss_id_idx on public.boss_attempts (boss_id);

-- user_file_progress
create index user_file_progress_file_id_idx on public.user_file_progress (file_id);

-- users
create index users_avatar_key_idx    on public.users (avatar_key);
create index users_last_file_id_idx  on public.users (last_file_id);

-- store
create index store_items_category_id_idx on public.store_items (category_id);

-- social & ledgers
create index friendships_sender_id_idx   on public.friendships (sender_id);
create index friendships_receiver_id_idx on public.friendships (receiver_id);
create index user_purchases_user_id_idx  on public.user_purchases (user_id);
create index user_purchases_item_id_idx  on public.user_purchases (item_id);
create index xp_history_user_id_idx      on public.xp_history (user_id);
create index coins_history_user_id_idx   on public.coins_history (user_id);


-- =============================================================================
-- PENDING (لسه ما اتعملتش — مش جزء من السكيما، ومش هتتكتب هنا لما تتعمل)
-- =============================================================================

-- 1. بناء delete-account Edge Function.
--
-- 2. UserStatus في Dart: شيل 'banned' وخليها 'active'/'deleted'.
--
-- 3. دالة الـ RPC اللي بتقفل محاولة السولو (docs/battle-decisions.md §3).
--
-- 4. الفجوات المسجّلة في README §8.
