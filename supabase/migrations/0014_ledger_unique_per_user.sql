-- =============================================================================
-- 0014_ledger_unique_per_user.sql
--
-- 0005 حطّ unique (source_type, source_id) على السجلين.
-- ده كان كافي للـ XP لأن source_id = battles.id (فريد أصلاً في الدنيا كلها).
--
-- لكن الكوينز بقت مربوطة بالإنجاز، يعني source_id = file_id.
-- و file_id بيتكرر مع كل لاعب. يعني أول لاعب ياخد كوينز الملف ده،
-- وأي لاعب تاني بيتحطم على الـ unique ومش بياخد حاجة أبداً.
--
-- الحل: المفتاح لازم يشمل اللاعب نفسه.
--   (user_id, source_type, source_id)
-- يعني "نفس الإنجاز بيتحسب مرة واحدة لكل لاعب".
--
-- الجدولين فاضيين، فمفيش صفوف هتتعارض.
-- =============================================================================

alter table public.xp_history
  drop constraint xp_history_source_unique,
  add constraint xp_history_user_source_unique
    unique (user_id, source_type, source_id);

alter table public.coins_history
  drop constraint coins_history_source_unique,
  add constraint coins_history_user_source_unique
    unique (user_id, source_type, source_id);
