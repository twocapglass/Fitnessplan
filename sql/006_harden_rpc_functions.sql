-- Security-advisor hardening (flagged by Supabase's own linter right after
-- 005 shipped): the four RPCs are SECURITY DEFINER but (a) had no explicit
-- search_path, letting a role that can create objects earlier in search_path
-- shadow an unqualified identifier, and (b) were still executable by `anon`
-- because Postgres grants EXECUTE to PUBLIC by default and nothing had ever
-- revoked it -- only `grant ... to authenticated` was added on top. Neither
-- was practically exploitable (anon has no auth.uid(), so every path just
-- raises/FK-fails) but both are free to close and are exactly what the
-- linter recommends.

alter function create_household(text, text) set search_path = public, pg_temp;
alter function join_household(text, text)   set search_path = public, pg_temp;
alter function approve_member(uuid, uuid)   set search_path = public, pg_temp;
alter function reject_member(uuid, uuid)    set search_path = public, pg_temp;

revoke execute on function create_household(text, text) from public;
revoke execute on function join_household(text, text)   from public;
revoke execute on function approve_member(uuid, uuid)   from public;
revoke execute on function reject_member(uuid, uuid)    from public;

grant execute on function create_household(text, text) to authenticated;
grant execute on function join_household(text, text)   to authenticated;
grant execute on function approve_member(uuid, uuid)   to authenticated;
grant execute on function reject_member(uuid, uuid)    to authenticated;
