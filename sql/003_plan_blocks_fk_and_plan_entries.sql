-- FK fix: plan_blocks.household_id pre-existed from 001, so 002's
-- "add column if not exists" was a no-op there and skipped the FK. Add it now.
alter table plan_blocks
  add constraint plan_blocks_household_id_fkey
  foreign key (household_id) references households(id);

-- plan_entries: referenced throughout the live app (SB_ENTRIES = 'plan_entries')
-- and by supabase-client.js / plan-engine.js docs, but never actually created in
-- the live DB. Schema inferred from the live HTML's actual read/write shape:
--   { id: 'a:'+p+':'+day+':'+stamp, person, kind: 'activity'|'weight'|'meal'|'food'|
--     'plate'|'shopitem'|'goal'|'coachnote', day, data: {...} }
-- id is a composed text key (same style as plan_ticks.id), day is nullable
-- (food/plate entries pass day: null), data is freeform jsonb.
create table if not exists plan_entries (
  id           text primary key,
  household_id uuid references households(id),
  person       text not null,
  kind         text not null,
  day          date,
  data         jsonb not null default '{}'::jsonb,
  updated_at   timestamptz not null default now()
);

create index if not exists plan_entries_person_kind_idx on plan_entries (person, kind);
create index if not exists plan_entries_day_idx on plan_entries (day);

alter table plan_entries enable row level security;

-- Match the current anon-permissive pattern used by plan_ticks / plan_blocks
-- today (pre-Step-2 lockdown).
create policy "read"   on plan_entries for select to anon using (true);
create policy "insert" on plan_entries for insert to anon with check (true);
create policy "update" on plan_entries for update to anon using (true) with check (true);
create policy "delete" on plan_entries for delete to anon using (true);
