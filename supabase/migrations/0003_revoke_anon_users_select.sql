-- =============================================================================
-- 0003_revoke_anon_users_select.sql
--
-- anon كان معاه SELECT على users من أيام check-email-exists.
-- الدالة بقت بتشتغل بـ service_role، ومفيش policy لـ anon على users،
-- فكان بيرجع صفر صفوف دايمًا. grant مالوش أي لازمة.
--
-- authenticated بيفضل معاه SELECT — محتاجه عشان يقرا صفه.
-- =============================================================================

revoke select on public.users from anon;
