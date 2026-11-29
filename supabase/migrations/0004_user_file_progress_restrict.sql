-- =============================================================================
-- 0004_user_file_progress_restrict.sql
--
-- قرار 0004 القديم: صفوف users عمرها ما بتتمسح (الحذف = status='deleted').
-- و user_file_progress كان فيها ON DELETE CASCADE على user_id،
-- يعني بتقول العكس: "لو اليوزر اتمسح، امسح تقدمه".
--
-- بنحولها RESTRICT: لو حد حاول يمسح يوزر عنده تقدم، الداتابيز ترفض
-- بدل ما تمسح البيانات بصمت.
--
-- الـ cascade على file_id بتفضل زي ما هي — لو الملف نفسه اتمسح،
-- التقدم المرتبط بيه مالوش معنى.
-- =============================================================================

alter table public.user_file_progress
  drop constraint user_file_progress_user_id_fkey;

alter table public.user_file_progress
  add constraint user_file_progress_user_id_fkey
  foreign key (user_id) references public.users (id) on delete restrict;
