-- =============================================================================
-- 0026_batch_leaderboard.sql
--
-- ترتيب "الدفعة" (batch): المستخدمين في نفس الكلية + نفس السنة الدراسية.
--
-- القواعد:
--  - الترتيب: xp DESC (الأعلى أولاً)
--  - في حالة التعادل في xp: أقدم حساب أولاً (created_at ASC)
--  - فقط المستخدمين النشطين (status = 'active')
--  - البداية من الرتبة 1 (row_number)
--
-- لماذا SECURITY DEFINER: سياسة RLS الحالية (users_select_own) تمنع أي
-- authenticated من قراءة صفوف المستخدمين التانيين، فالدالة بتقرأ
-- الجميع داخل الدفعة كاملًا.
--
-- الأعمدة المُرجعة آمنة (مفيش email / avatar_key / last_file_id / ...):
-- id, name, nickname, xp, level, rank_key + rn (الرتبة).
-- =============================================================================

create or replace function public.get_batch_leaderboard(
  p_college_id uuid,
  p_academic_year int
)
returns jsonb
language sql
security definer
as $$
  select coalesce(
    jsonb_agg(to_jsonb(t) order by t.rn),
    '[]'::jsonb
  )
  from (
    select
      row_number() over (order by xp desc, created_at asc) as rn,
      id,
      name,
      nickname,
      xp,
      level,
      rank_key
    from public.users
    where college_id = p_college_id
      and academic_year = p_academic_year
      and status = 'active'
  ) t;
$$;

-- grant للـ authenticated فقط (مفيش execute للـ public/anon)
revoke all on function public.get_batch_leaderboard(uuid, int) from public;
grant execute on function public.get_batch_leaderboard(uuid, int) to authenticated;
