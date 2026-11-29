-- =============================================================================
-- 0002_drop_questions_status.sql
--
-- questions.status اتحط وأنا فاكر إنه معناه "السؤال اتجاوب ولا لأ".
-- ده مش صفة السؤال: "اتجاوب" بتتسجل في battle_answers (chosen_answer / is_correct).
-- والعمود مش مستخدم في أي كود، وكل الأسئلة اللي هتتحط هتبقى شغالة.
--
-- فبيتشال، ومعاه بيتشال من questions_public.
--
-- ملحوظة: CREATE OR REPLACE VIEW مش بيسمح بحذف عمود من الـ view —
-- بيسمح بس بزيادة أعمدة في الآخر. فبنعمل drop + create، وبعدها لازم
-- نعيد الـ grant لأن الصلاحيات بتروح مع الـ drop.
-- =============================================================================

drop view if exists public.questions_public;

create view public.questions_public as
select id, content, choices, type, subject_id, "time", source
from public.questions;

grant select on public.questions_public to authenticated;

alter table public.questions
  drop column if exists status;
