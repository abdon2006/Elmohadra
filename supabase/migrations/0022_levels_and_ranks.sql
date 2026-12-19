-- =============================================================================
-- 0022_levels_and_ranks.sql
--
-- الليفل والرانك بقوا قاعدة على السيرفر، في مكان واحد.
--
-- المنحنى اللي اتفقنا عليه:
--   - تكلفة الانتقال من ليفل L لـ L+1 = 100 × L
--   - مجموع الـ XP المطلوب توصل ليفل L = 50 × L × (L-1)
--   - يعني: 100 → ليفل 2 · 1,000 → 5 · 4,500 → 10 · 19,000 → 20
--
-- ليه 19,000 = ليفل 20: الترم كله (75 ملف × ~200 XP + بوسات) ≈ 20,000،
-- فآخر الترم بيدخل أول "خبير" بالظبط. مش عايزين حد يوصل السقف في ترم.
--
-- تلات دوال:
--   level_for_xp(xp)      → رقم الليفل (رياضة بحتة، immutable)
--   rank_for_level(level) → مفتاح الرانك (case، immutable)
--   grant_xp(user, xp)    → المكان الوحيد اللي بيكتب xp + level + rank_key
--
-- العميل مش بينادي على أي واحدة منهم: بيقرا level و rank_key من صفه.
-- أي مصدر XP جديد (بوس، فريند) بينادي grant_xp — مش بيكتب users.xp بنفسه.
-- كده مستحيل ننسى نحدّث الليفل (وده اللي كان بيحصل قبل كده).
-- =============================================================================

-- ── 1. من XP لليفل ─────────────────────────────────────────────────────────
-- المعادلة: floor((1 + sqrt(1 + 0.08 × xp)) / 2)
-- numeric مش float عشان الحدود تبقى مضبوطة (19,000 لازم تطلع 20 مش 19).
create or replace function public.level_for_xp(p_xp integer)
returns integer
language sql
immutable
as $$
  select greatest(
    1,
    floor(
      (1 + sqrt(1 + 0.08::numeric * greatest(coalesce(p_xp, 0), 0))) / 2
    )::integer
  );
$$;

-- ── 2. من ليفل لرانك ───────────────────────────────────────────────────────
-- المفاتيح دي هي اللي هتتربط بيها صور البادجات لاحقًا.
create or replace function public.rank_for_level(p_level integer)
returns text
language sql
immutable
as $$
  select case
           when p_level >= 50 then 'conqueror'
           when p_level >= 35 then 'legend'
           when p_level >= 20 then 'expert'
           when p_level >= 11 then 'skilled'
           when p_level >= 6  then 'trainee'
           else 'beginner'
         end;
$$;

-- ── 3. العمود ──────────────────────────────────────────────────────────────
-- rank_key للسيرفر بس: عمود جديد مش في column grants، فمحدش من العميل يقدر
-- يكتبه (زي level و xp بالظبط).
alter table public.users
  add column if not exists rank_key text not null default 'beginner';

alter table public.users
  drop constraint if exists users_rank_key_check;

alter table public.users
  add constraint users_rank_key_check check (
    rank_key in ('beginner', 'trainee', 'skilled', 'expert', 'legend', 'conqueror')
  );

-- ── 4. المكان الوحيد اللي بيوزّع XP ────────────────────────────────────────
-- update واحد بيحسب level و rank_key من نفس قيمة الـ xp الجديدة، فمفيش فرصة
-- إن الصف يفضل بليفل قديم. p_amount سالب بيتقص لصفر: مفيش خصم XP في الـ MVP.
create or replace function public.grant_xp(
  p_user_id uuid,
  p_amount  integer
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_xp    integer;
  v_level integer;
  v_rank  text;
begin
  update public.users
     set xp = coalesce(xp, 0) + greatest(coalesce(p_amount, 0), 0),
         level = public.level_for_xp(
           coalesce(xp, 0) + greatest(coalesce(p_amount, 0), 0)
         ),
         rank_key = public.rank_for_level(
           public.level_for_xp(
             coalesce(xp, 0) + greatest(coalesce(p_amount, 0), 0)
           )
         )
   where id = p_user_id
  returning xp, level, rank_key into v_xp, v_level, v_rank;

  if not found then
    raise exception 'user_not_found';
  end if;

  return jsonb_build_object(
    'xp',       v_xp,
    'level',    v_level,
    'rank_key', v_rank
  );
end;
$$;

-- ── 5. باكفيل للموجودين ────────────────────────────────────────────────────
-- أي صف اتسجل قبل الدالة دي عنده level = 1 مهما كان الـ xp بتاعه.
update public.users
   set level    = public.level_for_xp(coalesce(xp, 0)),
       rank_key = public.rank_for_level(public.level_for_xp(coalesce(xp, 0)));

-- ── 6. الصلاحيات ───────────────────────────────────────────────────────────
-- grant_xp تقدر تدي نفسها XP لو العميل قدر ينادي عليها — تتقفل تمامًا.
-- والدالتين التانيتين مش محتاجهم العميل، فبيتقفلوا كمان.
revoke all on function public.level_for_xp(integer)   from public, anon, authenticated;
revoke all on function public.rank_for_level(integer) from public, anon, authenticated;
revoke all on function public.grant_xp(uuid, integer) from public, anon, authenticated;
