-- =============================================================================
-- 0007_battles_status_check.sql
--
-- battles.status كان default 'active' — وهي قيمة مش موجودة في التصميم أصلاً.
--
-- القيم الصح (docs/battle-decisions.md):
--   'in_progress' → اللعب شغال
--   'completed'   → اللاعب خلّص كل الأسئلة
--   'expired'     → المحاولة اتقفلت من غير إكمال
--
-- الـ default بقى 'in_progress' لأننا قررنا إن صف الـ battles بيتعمل قبل
-- اللعب، مش بعده — فالصف بيبدأ شغال.
--
-- الجدول فاضي، فمفيش صفوف محتاجة backfill.
-- =============================================================================

alter table public.battles
  alter column status set default 'in_progress';

alter table public.battles
  add constraint battles_status_check
  check (status in ('in_progress', 'completed', 'expired'));
