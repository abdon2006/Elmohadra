-- =============================================================================
-- 0009_rpc_answer_question.sql
--
-- دالة واحدة بتحكم على إجابة واحدة.
--
-- ليه محتاجينها: العميل بيقرا الأسئلة من questions_public، والـ view مش فيها
-- answer. فمفيش طريقة يعرف إن الإجابة صح ولا غلط غير إن السيرفر يقوله.
-- وبنفس الوقت الإجابة الصح ما بتتكشفش غير بعد ما هو يجاوب السؤال ده — فمفيش
-- فايدة من معرفتها.
--
-- الدالة security definer لأن العميل معندوش INSERT على battle_answers.
-- عشان كده كل التحقق (مين إنت، المحاولة بتاعتك، السؤال في الملف) لازم يتعمل
-- جواها — RLS مش هتحمينا هنا.
--
-- الإدخال المتكرر آمن: نفس (battle_id, question_id) بيرجع النتيجة المسجلة.
-- =============================================================================

create or replace function public.answer_question(
  p_battle_id   uuid,
  p_question_id uuid,
  p_chosen_key  text,
  p_time_taken  integer
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_uid        uuid := auth.uid();
  v_battle     public.battles%rowtype;
  v_existing   public.battle_answers%rowtype;
  v_answer     text;
  v_limit      integer;
  v_time_taken integer;
  v_is_correct boolean;
begin
  if v_uid is null then
    raise exception 'not_authenticated';
  end if;

  select * into v_battle from public.battles where id = p_battle_id;
  if not found then
    raise exception 'battle_not_found';
  end if;
  if v_battle.player1_id is distinct from v_uid then
    raise exception 'not_your_battle';
  end if;
  if v_battle.type is distinct from 'solo' then
    raise exception 'not_a_solo_battle';
  end if;
  if v_battle.status is distinct from 'in_progress' then
    raise exception 'battle_not_active';
  end if;

  -- السؤال لازم يكون تابع لملف المحاولة
  if not exists (
    select 1
    from public.file_questions fq
    where fq.file_id = v_battle.file_id
      and fq.question_id = p_question_id
  ) then
    raise exception 'question_not_in_file';
  end if;

  select q.answer, q."time"
    into v_answer, v_limit
  from public.questions q
  where q.id = p_question_id;

  -- اتجاوب قبل كده؟ رجّع نفس النتيجة (idempotent)
  select * into v_existing
  from public.battle_answers
  where battle_id = p_battle_id and question_id = p_question_id;

  if found then
    return jsonb_build_object(
      'is_correct',  v_existing.is_correct,
      'correct_key', v_answer,
      'time_taken',  v_existing.time_taken
    );
  end if;

  -- الوقت المحسوب هو اللي بينزل الداتابيز، مش اللي العميل بعته
  v_time_taken := least(greatest(coalesce(p_time_taken, 0), 0), v_limit);

  -- مفتاح مش من الاختيارات = غلط، مش خطأ في الدالة
  v_is_correct := (p_chosen_key is not null and p_chosen_key = v_answer);

  insert into public.battle_answers
    (battle_id, user_id, question_id, chosen_answer, time_taken, is_correct)
  values
    (p_battle_id, v_uid, p_question_id, p_chosen_key, v_time_taken, v_is_correct);

  return jsonb_build_object(
    'is_correct',  v_is_correct,
    'correct_key', v_answer,
    'time_taken',  v_time_taken
  );
end;
$$;

revoke all on function public.answer_question(uuid, uuid, text, integer) from public;
grant execute on function public.answer_question(uuid, uuid, text, integer) to authenticated;
