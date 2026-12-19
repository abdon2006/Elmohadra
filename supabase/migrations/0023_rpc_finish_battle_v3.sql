-- =============================================================================
-- 0023_rpc_finish_battle_v3.sql
--
-- نسخة معدّلة من 0017. تغييران:
--
-- 1. العدّادات بقت للسولو كمان (كانت للفريند بس):
--      total_battles  +1   لأي محاولة توصل completed
--      won_battles    +1   لو passed
--      defeat_battles +1   لو مش passed
--      draw_battles        مش بتتلمس — التعادل مالوش معنى غير في باتل الفريند
--
--    "passed" هنا = عدّى 50% من أسئلة الملف. يعني الخسارة قدام الكمبيوتر
--    خسارة، ومش لازم حد تاني عشان تتسجل.
--
--    المحاولة المتروكة (expired) مش بتوصل هنا أصلًا (بترفض بـ
--    battle_not_active)، فمفيش خسارة بتتسجل من غير ما اللاعب يخلص.
--
-- 2. الـ XP بقى بيدخل من grant_xp (0022) — اللي بيحدّث xp + level + rank_key
--    مع بعض. finish_battle مبقاش بيكتب users.xp بنفسه.
--
-- الإدخال المتكرر آمن زي الأول: لو المحاولة completed، الدالة بترجع من
-- غير أي عدّ أو مكافأة زيادة.
--
-- باقي الدالة زي 0017: نفس الشيكات، نفس الكوينز، نفس user_file_progress.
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
  v_uid          uuid := auth.uid();
  v_battle       public.battles%rowtype;
  v_total_q      integer;
  v_correct      integer;
  v_xp_perf      integer;
  v_xp_reward    integer;
  v_best_xp      integer;
  v_passed       boolean;
  v_coins        integer := 0;
  v_inserted     integer;

  c_coin_pass    constant integer := 10;
  c_coin_good    constant integer := 15;
  c_coin_perfect constant integer := 25;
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

  -- ── إدخال متكرر: رجّع النتيجة المخزنة من غير أي مكافأة زيادة ───────────
  if v_battle.status = 'completed' then
    select (count(*) filter (where is_correct))::int into v_correct
    from public.battle_answers where battle_id = p_battle_id;

    -- ملحوظة: الكوينز بقت مربوطة بالملف مش بالمحاولة، فمفيش طريقة نعرف
    -- الحصة اللي المحاولة دي بالذات كسبتها. بنرجّع إجمالي اللاعب على الملف.
    return jsonb_build_object(
      'correct_count',   v_correct,
      'total_questions', v_total_q,
      'passed',          (v_correct * 2) >= v_total_q,
      'xp_performance',  v_battle.player1_xp,
      'xp_earned',       coalesce((
        select xh.xp_earned from public.xp_history xh
        where xh.user_id = v_uid
          and xh.source_type = 'solo'
          and xh.source_id = p_battle_id
      ), 0),
      'coins_earned',    coalesce((
        select sum(ch.coins_earned) from public.coins_history ch
        where ch.user_id = v_uid
          and ch.source_type in ('solo_pass', 'solo_good', 'solo_perfect')
          and ch.source_id = v_battle.file_id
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

  -- ── 2. الأداء ──────────────────────────────────────────────────────────
  select (count(*) filter (where is_correct))::int into v_correct
  from public.battle_answers where battle_id = p_battle_id;

  -- XP الأداء = مجموع الثواني الفاضلة في الأسئلة الصح
  select coalesce(sum(q."time" - ba.time_taken), 0)::int into v_xp_perf
  from public.battle_answers ba
  join public.questions q on q.id = ba.question_id
  where ba.battle_id = p_battle_id
    and ba.is_correct;

  v_passed := (v_correct * 2) >= v_total_q;

  -- ── 3. المكافأة = الفرق عن أحسن أداء سابق ──────────────────────────────
  v_best_xp := coalesce((
    select ufp.best_xp from public.user_file_progress ufp
    where ufp.user_id = v_uid and ufp.file_id = v_battle.file_id
  ), 0);

  v_xp_reward := greatest(v_xp_perf - v_best_xp, 0);

  -- ── 4. battles (الأداء الخام) ──────────────────────────────────────────
  update public.battles
     set player1_xp = v_xp_perf,
         total_xp   = v_xp_perf,
         status     = 'completed'
   where id = p_battle_id;

  -- ── 5. العدّادات ────────────────────────────────────────────────────────
  -- السولو بيتحسب زي الفريند. draw_battles مش بتتلمس هنا عن قصد.
  update public.users
     set total_battles  = coalesce(total_battles, 0) + 1,
         won_battles    = coalesce(won_battles, 0)
                          + case when v_passed then 1 else 0 end,
         defeat_battles = coalesce(defeat_battles, 0)
                          + case when v_passed then 0 else 1 end
   where id = v_uid;

  -- ── 6. xp_history + users (xp/level/rank) ──────────────────────────────
  -- بيتكتب صف دايماً، حتى لو المكافأة صفر: كل محاولة ليها صف واحد بالظبط.
  insert into public.xp_history (user_id, source_type, source_id, xp_earned)
  values (v_uid, 'solo', p_battle_id, v_xp_reward);

  perform public.grant_xp(v_uid, v_xp_reward);

  -- ── 7. كوينز السولو: سلّم 3 درجات، كل درجة مرة واحدة لكل ملف ──────────
  if v_passed then
    insert into public.coins_history (user_id, source_type, source_id, coins_earned)
    values (v_uid, 'solo_pass', v_battle.file_id, c_coin_pass)
    on conflict (user_id, source_type, source_id) do nothing
    returning coins_earned into v_inserted;

    v_coins := v_coins + coalesce(v_inserted, 0);
  end if;

  if v_correct * 10 >= v_total_q * 8 then
    insert into public.coins_history (user_id, source_type, source_id, coins_earned)
    values (v_uid, 'solo_good', v_battle.file_id, c_coin_good)
    on conflict (user_id, source_type, source_id) do nothing
    returning coins_earned into v_inserted;

    v_coins := v_coins + coalesce(v_inserted, 0);
  end if;

  if v_correct = v_total_q then
    insert into public.coins_history (user_id, source_type, source_id, coins_earned)
    values (v_uid, 'solo_perfect', v_battle.file_id, c_coin_perfect)
    on conflict (user_id, source_type, source_id) do nothing
    returning coins_earned into v_inserted;

    v_coins := v_coins + coalesce(v_inserted, 0);
  end if;

  if v_coins > 0 then
    update public.users
       set coins = coalesce(coins, 0) + v_coins
     where id = v_uid;
  end if;

  -- ── 8. ملف التقدم ──────────────────────────────────────────────────────
  -- بيتعمل مع أي محاولة. completed_at بيتكتب بس أول مرة تعدّي
  -- (وده اللي بيفتح البوس).
  insert into public.user_file_progress (user_id, file_id, best_xp, completed_at)
  values (
    v_uid,
    v_battle.file_id,
    v_xp_perf,
    case when v_passed then now() else null end
  )
  on conflict (user_id, file_id) do update
    set best_xp = greatest(public.user_file_progress.best_xp, excluded.best_xp),
        completed_at = coalesce(
          public.user_file_progress.completed_at,
          excluded.completed_at
        );

  return jsonb_build_object(
    'correct_count',   v_correct,
    'total_questions', v_total_q,
    'passed',          v_passed,
    'xp_performance',  v_xp_perf,
    'xp_earned',       v_xp_reward,
    'coins_earned',    v_coins
  );
end;
$$;

revoke all on function public.finish_battle(uuid) from public;
grant execute on function public.finish_battle(uuid) to authenticated;
