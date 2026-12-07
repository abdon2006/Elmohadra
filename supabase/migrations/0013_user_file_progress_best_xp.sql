-- =============================================================================
-- 0013_user_file_progress_best_xp.sql
--
-- XP الإعادة بقى "الفرق عن أحسن أداء سابق"، مش نسبة ثابتة.
-- عشان ده يشتغل، محتاجين نعرف أحسن XP وصله اللاعب على الملف — عمود best_xp.
--
-- و completed_at كان not null default now()، يعني الصف معناه "الملف اتعدّى".
-- بس دلوقتي الصف لازم يتعمل مع *أي* محاولة (حتى الساقطة) عشان best_xp يتسجل.
-- فبقى nullable: null = اللاعب حاول بس لسه ما عدّاش.
--
-- أثره على فتح البوس: الفحص بقى `completed_at is not null`، مش "فيه صف".
--
-- الصفوف الموجودة بتحتفظ بقيمتها، و best_xp بيبدأ من 0.
-- =============================================================================

alter table public.user_file_progress
  add column best_xp integer not null default 0,
  add constraint user_file_progress_best_xp_check check (best_xp >= 0);

alter table public.user_file_progress
  alter column completed_at drop default;

alter table public.user_file_progress
  alter column completed_at drop not null;
