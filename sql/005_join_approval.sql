-- Join-approval flow: an invite code alone is no longer sufficient to reach
-- household data. join_household() now inserts the requester as 'pending';
-- an existing 'approved' member must call approve_member() (or reject_member())
-- before the requester's household_id grants access to plan_ticks/plan_entries/
-- plan_blocks. create_household() still inserts its creator as 'approved'
-- immediately (no one to approve a brand-new household's first member).

alter table household_members add column if not exists status text not null default 'pending';

-- Backfill: both existing members (chris, martina) are already-established,
-- not pending requests -- the ALTER above would otherwise default them to
-- 'pending' and lock them out once the RLS below lands.
update household_members set status = 'approved' where status = 'pending';

alter table household_members
  add constraint household_members_status_check check (status in ('pending', 'approved'));

create or replace function create_household(p_name text, p_person_key text)
returns households
language plpgsql
security definer
as $$
declare
  h households;
begin
  insert into households (name) values (p_name) returning * into h;
  insert into household_members (household_id, user_id, person_key, status)
    values (h.id, auth.uid(), p_person_key, 'approved');
  return h;
end;
$$;

create or replace function join_household(p_invite_code text, p_person_key text)
returns households
language plpgsql
security definer
as $$
declare
  h households;
begin
  select * into h from households where invite_code = p_invite_code;
  if h.id is null then
    raise exception 'No household found for that invite code';
  end if;
  insert into household_members (household_id, user_id, person_key, status)
    values (h.id, auth.uid(), p_person_key, 'pending')
    on conflict (household_id, user_id) do nothing;
  return h;
end;
$$;

create or replace function approve_member(p_household_id uuid, p_user_id uuid)
returns void
language plpgsql
security definer
as $$
begin
  if not exists (
    select 1 from household_members
    where household_id = p_household_id and user_id = auth.uid() and status = 'approved'
  ) then
    raise exception 'Only an approved household member can approve join requests';
  end if;
  update household_members set status = 'approved'
    where household_id = p_household_id and user_id = p_user_id;
end;
$$;

create or replace function reject_member(p_household_id uuid, p_user_id uuid)
returns void
language plpgsql
security definer
as $$
begin
  if not exists (
    select 1 from household_members
    where household_id = p_household_id and user_id = auth.uid() and status = 'approved'
  ) then
    raise exception 'Only an approved household member can reject join requests';
  end if;
  delete from household_members
    where household_id = p_household_id and user_id = p_user_id and status = 'pending';
end;
$$;

grant execute on function approve_member(uuid, uuid) to authenticated;
grant execute on function reject_member(uuid, uuid) to authenticated;

-- household_members read policy: your own row always (so a pending requester
-- can see their own pending status), and the full roster only if you are
-- yourself an approved member (needed for the approver's pending-list UI).
drop policy "members can read own membership rows" on household_members;
create policy "members can read own membership rows" on household_members for select
  using (
    user_id = auth.uid()
    or household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved')
  );

-- Tighten plan_ticks / plan_entries / plan_blocks: household membership alone
-- is no longer sufficient -- must be 'approved'.
drop policy "household read" on plan_ticks;
drop policy "household insert" on plan_ticks;
drop policy "household update" on plan_ticks;

create policy "household read" on plan_ticks for select to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "household insert" on plan_ticks for insert to authenticated
  with check (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "household update" on plan_ticks for update to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'))
  with check (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));

drop policy "household read" on plan_entries;
drop policy "household insert" on plan_entries;
drop policy "household update" on plan_entries;
drop policy "household delete" on plan_entries;

create policy "household read" on plan_entries for select to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "household insert" on plan_entries for insert to authenticated
  with check (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "household update" on plan_entries for update to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'))
  with check (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "household delete" on plan_entries for delete to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));

drop policy "household read" on plan_blocks;
drop policy "household insert" on plan_blocks;
drop policy "household update" on plan_blocks;
drop policy "household delete" on plan_blocks;

create policy "household read" on plan_blocks for select to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "household insert" on plan_blocks for insert to authenticated
  with check (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "household update" on plan_blocks for update to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'))
  with check (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "household delete" on plan_blocks for delete to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
