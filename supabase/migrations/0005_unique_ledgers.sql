-- =============================================================================
-- 0005_unique_ledgers.sql
--
-- xp_history و coins_history كانوا سجلات بلا قيد: مفيش حاجة بتمنع تسجيل نفس
-- المكافأة مرتين. أي retry في حساب الـ XP على السيرفر، أو طلبين متزامنين،
-- بيضاعفوا الـ XP بصمت.
--
-- الـ unique ده بيمنع إن *نفس المحاولة* تتسجل مرتين (source_id = battles.id).
-- ما بيمنعش اللاعب يلعب تاني: كل إعادة صف battles جديد، يعني source_id جديد،
-- يعني مسموح له XP.
--
-- الجدولين فاضيين دلوقتي، فمفيش صفوف هتتعارض.
-- =============================================================================

alter table public.xp_history
  add constraint xp_history_source_unique unique (source_type, source_id);

alter table public.coins_history
  add constraint coins_history_source_unique unique (source_type, source_id);
