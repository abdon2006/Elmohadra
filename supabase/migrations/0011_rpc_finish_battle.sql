-- =============================================================================
-- 0010_rpc_finish_battle.sql
--
-- بتقفل محاولة السولو وتحسب المكافآت. النداء الأخير، وبس.
--
-- مفيش أي إجابة بتيجي من العميل: الدالة بتقرا battle_answers اللي اتكتبت
-- سؤال سؤال عن طريق answer_question. الأسئلة اللي ملهاش صف = timeout،
-- وبتتكتب هنا.
--
-- كله في transaction واحد: battles + battle_answers + xp_history +
-- coins_history + users + user_file_progress. أي فشل بيلغي الكل.
--
-- security definer: العميل معندوش كتابة على ولا واحد من الجداول دي.
-- =============================================================================

create or replace function public.finish_battle(
  p_battle_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_uid         uuid := auth.uid();
  v_battle      public.battles%rowtype;
  v_total_q     integer;
  v_correct     integer;
  v_xp          integer;
  v_xp_awarded  integer;
  v_coins       integer := 0;
  v_first_time  boolean;
  v_passed      boolean;
begin
  if v_uid is null then
    raise exception 'not_authenticated';
  end if;

  -- for update: يمنع نداءين متزامنين لنفس المحاولة
  select * into v_battle from public.battles where id = p_battle_id for update;
  if not found then
    raise exception 'battle_not_found';
  end if;
  if v_battle.player1_id is distinct from v_uid then
    raise exception 'not_your_battle';
  end if;
  if v_battle.type is distinct from 'solo' then
    raise exception 'not_a_solo_battle';
  end if;

  select count(*)::int into v_total_q
  from public.file_questions
  where file_id = v_battle.file_id;

  if v_total_q = 0 then
    raise exception 'file_has_no_questions';
  end if;

  -- ── إدخال متكرر: رجّع نفس النتيجة من غير أي مكافأة زيادة ──────────────
  if v_battle.status = 'completed' then
    select (count(*) filter (where is_correct))::int into v_correct
    from public.battle_answers where battle_id = p_battle_id;

    return jsonb_build_object(
      'correct_count',   v_correct,
      'total_questions', v_total_q,
      'passed',          (v_correct * 2) >= v_total_q,
      'xp_earned',       v_battle.player1_xp,
      'coins_earned',    coalesce((
        select ch.coins_earned from public.coins_history ch
        where ch.source_type = 'solo' and ch.source_id = p_battle_id
      ), 0)
    );
  end if;

  if v_battle.status is distinct from 'in_progress' then
    raise exception 'battle_not_active';
  end if;

  -- ── 1. الأسئلة اللي ملهاش صف = timeout ─────────────────────────────────
  insert into public.battle_answers
    (battle_id, user_id, question_id, chosen_answer, time_taken, is_correct)
  select p_battle_id, v_uid, fq.question_id, null, q."time", false
  from public.file_questions fq
  join public.questions q on q.id = fq.question_id
  where fq.file_id = v_battle.file_id
    and not exists (
      select 1 from public.battle_answers ba
      where ba.battle_id = p_battle_id
        and ba.question_id = fq.question_id
    )
  on conflict (battle_id, question_id) do nothing;

  -- ── 2. الحساب ─────────────────────────────────────────────────────────
  select (count(*) filter (where is_correct))::int into v_correct
  from public.battle_answers where battle_id = p_battle_id;

  -- XP = مجموع الثواني الفاضلة في الأسئلة الصح
  select coalesce(sum(q."time" - ba.time_taken), 0)::int into v_xp
  from public.battle_answers ba
  join public.questions q on q.id = ba.question_id
  where ba.battle_id = p_battle_id
    and ba.is_correct;

  v_passed := (v_correct * 2) >= v_total_q;

  -- ── 3. أول مرة ولا إعادة ──────────────────────────────────────────────
  select exists (
    select 1 from public.user_file_progress
    where user_id = v_uid and file_id = v_battle.file_id
  ) into v_first_time;

  -- TODO(business): نسبة الـ XP في الإعادة. النص placeholder مؤقت.
  v_xp_awarded := case when v_first_time then v_xp else (v_xp / 2) end;

  -- TODO(business): أرقام الـ coins. صفر لحد ما تتحدد.
  v_coins := 0;

  -- ── 4. الكتابة ────────────────────────────────────────────────────────
  update public.battles
     set player1_xp = v_xp_awarded,
         total_xp   = v_xp_awarded,
         status     = 'completed'
   where id = p_battle_id;

  insert into public.xp_history (user_id, source_type, source_id, xp_earned)
  values (v_uid, 'solo', p_battle_id, v_xp_awarded);

  if v_coins > 0 then
    insert into public.coins_history (user_id, source_type, source_id, coins_earned)
    values (v_uid, 'solo', p_battle_id, v_coins);
  end if;

  update public.users
     set xp    = coalesce(xp, 0)    + v_xp_awarded,
         coins = coalesce(coins, 0) + v_coins
   where id = v_uid;

  if v_passed then
    insert into public.user_file_progress (user_id, file_id)
    values (v_uid, v_battle.file_id)
    on conflict do nothing;
  end if;

  return jsonb_build_object(
    'correct_count',   v_correct,
    'total_questions', v_total_q,
    'passed',          v_passed,
    'xp_earned',       v_xp_awarded,
    'coins_earned',    v_coins
  );
end;
$$;

revoke all on function public.finish_battle(uuid) from public;
grant execute on function public.finish_battle(uuid) to authenticated;
