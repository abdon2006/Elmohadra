-- =============================================================================
-- 0019_rpc_start_question.sql
--
-- التطبيق بيناديها لحظة ما السؤال يظهر على الشاشة. مش بيبعت وقت — السيرفر
-- هو اللي بيختم بساعته.
--
-- أول نداء للسؤال بيكسب: النداء التاني على نفس السؤال بيترمي (do nothing)،
-- فمفيش طريقة تفضّي العدّاد بعد ما بدأ.
-- =============================================================================

create or replace function public.start_question(
  p_battle_id   uuid,
  p_question_id uuid
)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_uid    uuid := auth.uid();
  v_battle public.battles%rowtype;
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

  insert into public.battle_question_starts (battle_id, question_id)
  values (p_battle_id, p_question_id)
  on conflict (battle_id, question_id) do nothing;
end;
$$;

revoke all on function public.start_question(uuid, uuid) from public;
grant execute on function public.start_question(uuid, uuid) to authenticated;
