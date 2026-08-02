-- Supabase's default privilege template auto-grants EXECUTE on every new
-- public-schema function to anon/authenticated/service_role directly (not
-- via PUBLIC), so 006's `revoke ... from public` didn't actually touch it --
-- confirmed via pg_proc.proacl still showing an explicit anon=X grant.
-- Revoke the anon grant explicitly; these RPCs all key off auth.uid() and
-- have no legitimate anon caller.
revoke execute on function create_household(text, text) from anon;
revoke execute on function join_household(text, text)   from anon;
revoke execute on function approve_member(uuid, uuid)   from anon;
revoke execute on function reject_member(uuid, uuid)    from anon;
