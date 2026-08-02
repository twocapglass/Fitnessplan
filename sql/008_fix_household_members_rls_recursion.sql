-- Fix: "infinite recursion detected in policy for relation household_members".
-- household_members' own SELECT policy (from 002, unchanged in shape by 005)
-- subqueries household_members from within its own USING clause. To evaluate
-- that subquery, Postgres has to apply the SAME policy to household_members
-- again, which subqueries household_members again, forever. This never broke
-- create_household()/join_household() (their internal INSERTs run as the
-- security-definer function owner, bypassing RLS entirely) -- it broke every
-- client-side SELECT on household_members added for join-approval
-- (getMyMembership(), listPendingMembers()), which is what the auth gate
-- calls right after creating/joining a household. The error there gets
-- swallowed by evaluate()'s .catch(), which falls back to re-rendering the
-- household-setup screen -- looking exactly like "create household" did
-- nothing, when it had actually already succeeded.
--
-- Standard fix: move the self-referential check into a SECURITY DEFINER
-- function. Its internal query runs as the function owner, which bypasses
-- RLS on household_members (no FORCE ROW LEVEL SECURITY is set), breaking
-- the cycle.

create or replace function is_approved_household_member(p_household_id uuid)
returns boolean
language sql
security definer
stable
set search_path = public, pg_temp
as $$
  select exists (
    select 1 from household_members
    where household_id = p_household_id and user_id = auth.uid() and status = 'approved'
  );
$$;

revoke execute on function is_approved_household_member(uuid) from public;
grant execute on function is_approved_household_member(uuid) to authenticated;

drop policy "members can read own membership rows" on household_members;
create policy "members can read own membership rows" on household_members for select
  using (user_id = auth.uid() or is_approved_household_member(household_id));

-- Same anon-grant gotcha as 006/007: Supabase's default privilege template
-- auto-grants execute to anon on every new public-schema function directly,
-- not via PUBLIC -- revoke it explicitly (see 009_revoke_anon_is_approved_household_member.sql).
