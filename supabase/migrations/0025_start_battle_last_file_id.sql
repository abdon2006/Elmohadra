-- =============================================================================
-- 0025_start_battle_last_file_id.sql
--
-- نسخة معدّلة من start_battle (النسخة الأصلية من 0009).
--
-- التغيير الوحيد: الكود بيقتبس "آخر ملف" (last_file_id) للـ user بعد ما
-- start_battle ينشئ محاولة جديدة على ملف معين. يعني لما اللاعب يبدأ معركة
-- على ملف، يبقى last_file_id = ملف المحاولة الجديدة.
--
-- استخدامات التاريخ:
--  - شاشة Home: كارت "آخر معركة" (الملف اللي بدأ عليه آخر مرة) وزر "العبها تاني"
--  - لو null → "ابدأ أول ملف" (الشاشة بتفحص null أولاً)
--
-- باقي الدالة زي الأصل: نفس الشيكات، نفس منطق إغلاق المحاولات القديمة،
-- نفس insert للباتل الجديد.
-- =============================================================================

create or replace function public.start_battle(p_file_id uuid)
returns jsonb
language plpgsql
security definer
set search_path to 'public', 'pg_temp'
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

  -- آخر ملف ابدأ عليه — للـ home screen ("آخر معركة" + زر "العبها تاني")
  update public.users
     set last_file_id = p_file_id
   where id = v_uid;

  return jsonb_build_object(
    'battle_id', v_battle_id,
    'file_id',   p_file_id
  );
end;
$$;
