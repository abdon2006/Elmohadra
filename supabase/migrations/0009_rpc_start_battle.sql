-- =============================================================================
-- 0009_rpc_start_battle.sql
--
-- بتفتح محاولة سولو جديدة. أول نداء في المسار، وبيتم قبل ما اللاعب يشوف
-- أول سؤال.
--
-- ليه محتاجينها: العميل معندوش INSERT على battles (ولا على أي جدول لعب).
-- والصف لازم يتعمل *قبل* اللعب عشان:
--   - answer_question تلاقي محاولة in_progress تكتب فيها
--   - expired يبقى ليه معنى (محاولة بدأت واتسابت)
--   - السيرفر يعرف وقت البداية، فمش بنعتمد على العميل في حساب الوقت
--
-- وبتقفل أي محاولة قديمة لنفس الملف في نفس الوقت — بدل ما تفضل
-- in_progress للأبد.
-- =============================================================================

create or replace function public.start_battle(
  p_file_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_uid       uuid := auth.uid();
  v_battle_id uuid;
begin
  if v_uid is null then
    raise exception 'not_authenticated';
  end if;

  if not exists (select 1 from public.files where id = p_file_id) then
    raise exception 'file_not_found';
  end if;

  -- ملف من غير أسئلة = محاولة مالهاش معنى
  if not exists (
    select 1 from public.file_questions where file_id = p_file_id
  ) then
    raise exception 'file_has_no_questions';
  end if;

  -- أي محاولة قديمة سايبة على نفس الملف تتقفل
  update public.battles
     set status = 'expired'
   where player1_id = v_uid
     and file_id = p_file_id
     and type = 'solo'
     and status = 'in_progress';

  insert into public.battles
    (player1_id, player2_id, file_id, status, type, created_by)
  values
    (v_uid, null, p_file_id, 'in_progress', 'solo', v_uid)
  returning id into v_battle_id;

  return jsonb_build_object(
    'battle_id', v_battle_id,
    'file_id',   p_file_id
  );
end;
$$;

revoke all on function public.start_battle(uuid) from public;
grant execute on function public.start_battle(uuid) to authenticated;
