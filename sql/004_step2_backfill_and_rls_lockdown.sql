-- Step 2 of 002_households_and_auth.sql, extended to also cover plan_entries
-- (which didn't exist when 002 was originally written). Single-household
-- deployment confirmed: one household ("Lati-Bordi"), both chris and martina
-- as members -- safe to backfill all existing rows to that household.

update plan_ticks   set household_id = (select id from households limit 1) where household_id is null;
update plan_entries set household_id = (select id from households limit 1) where household_id is null;
update plan_blocks  set household_id = (select id from households limit 1) where household_id is null;

-- Lock down plan_ticks
drop policy "insert" on plan_ticks;
drop policy "read"   on plan_ticks;
drop policy "update" on plan_ticks;

create policy "household read" on plan_ticks for select to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid()));
create policy "household insert" on plan_ticks for insert to authenticated
  with check (household_id in (select household_id from household_members where user_id = auth.uid()));
create policy "household update" on plan_ticks for update to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid()))
  with check (household_id in (select household_id from household_members where user_id = auth.uid()));

-- Lock down plan_entries
drop policy "read"   on plan_entries;
drop policy "insert" on plan_entries;
drop policy "update" on plan_entries;
drop policy "delete" on plan_entries;

create policy "household read" on plan_entries for select to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid()));
create policy "household insert" on plan_entries for insert to authenticated
  with check (household_id in (select household_id from household_members where user_id = auth.uid()));
create policy "household update" on plan_entries for update to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid()))
  with check (household_id in (select household_id from household_members where user_id = auth.uid()));
create policy "household delete" on plan_entries for delete to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid()));

-- Lock down plan_blocks
drop policy "read"   on plan_blocks;
drop policy "insert" on plan_blocks;
drop policy "update" on plan_blocks;
drop policy "delete" on plan_blocks;

create policy "household read" on plan_blocks for select to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid()));
create policy "household insert" on plan_blocks for insert to authenticated
  with check (household_id in (select household_id from household_members where user_id = auth.uid()));
create policy "household update" on plan_blocks for update to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid()))
  with check (household_id in (select household_id from household_members where user_id = auth.uid()));
create policy "household delete" on plan_blocks for delete to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid()));

-- Now that every row is backfilled, enforce it going forward.
alter table plan_ticks   alter column household_id set not null;
alter table plan_entries alter column household_id set not null;
alter table plan_blocks  alter column household_id set not null;
