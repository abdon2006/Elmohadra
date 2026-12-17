-- =============================================================================
-- 0018_battle_question_starts.sql
--
-- السيرفر محتاج يعرف السؤال بدأ إمتى، مش بس الإجابة اللي قبله اتسجلت إمتى.
-- الفرق بين الاتنين = شاشة الـ reveal + أي وقفة، والوقت ده كان بيتحسب على
-- السؤال الجاي ظلمًا.
--
-- سطر لكل سؤال، وأول نداء بيكسب (on conflict do nothing) — فأي محاولة
-- تفضّي العدّاد في نص السؤال بتترمي لوحدها.
--
-- الجدول مش بيتقرأ ولا بيتكتب من التطبيق: الوصول كله عن طريق RPCs
-- security definer، وعشان كده مفيش أي grant لـ anon/authenticated.
-- =============================================================================

create table public.battle_question_starts (
  battle_id   uuid not null references public.battles (id),
  question_id uuid not null references public.questions (id),
  started_at  timestamptz not null default now(),
  primary key (battle_id, question_id)
);

alter table public.battle_question_starts enable row level security;

revoke all on public.battle_question_starts from anon, authenticated;
