-- Stage 1 (Feature_Roadmap.md): onboarding survey storage.
-- Two tables, split by scope:
--   person_profiles     -- one row per (household_id, person_key): goals, body
--                           data, equipment, space, allergies, injuries,
--                           training frequency, cuisine/cooking preferences.
--   household_profiles  -- one row per household_id: shared answers
--                           (who cooks, cooking for kids).
-- `raw_answers jsonb` on both is a deliberate escape hatch: this is a first
-- pass at the question set (see Feature_Roadmap.md Stage 1), not the final
-- one -- new questions can land in raw_answers without a migration until
-- they're promoted to a typed column.

create table if not exists person_profiles (
  household_id         uuid not null references households(id) on delete cascade,
  person_key           text not null,
  goals                text[] not null default '{}',
  goals_other          text,
  height_cm            numeric,
  starting_weight_kg   numeric,
  age_years            int,
  equipment            text[] not null default '{}',
  equipment_other      text,
  space_environment    text[] not null default '{}',
  allergies            text[] not null default '{}',
  injuries_notes       text,
  sessions_per_week    int,
  minutes_per_session  int,
  cuisine_preferences  text[] not null default '{}',
  cuisine_other        text,
  cook_time_minutes    int,
  meal_prep_style      text,
  raw_answers          jsonb not null default '{}'::jsonb,
  completed_at         timestamptz,
  created_at           timestamptz not null default now(),
  updated_at           timestamptz not null default now(),
  primary key (household_id, person_key)
);

create table if not exists household_profiles (
  household_id       uuid primary key references households(id) on delete cascade,
  who_cooks          text,
  cooking_for_kids   boolean,
  raw_answers        jsonb not null default '{}'::jsonb,
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now()
);

alter table person_profiles enable row level security;
alter table household_profiles enable row level security;

-- Same approved-membership pattern as plan_ticks/plan_entries/plan_blocks (005).
create policy "household read" on person_profiles for select to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "household insert" on person_profiles for insert to authenticated
  with check (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "household update" on person_profiles for update to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'))
  with check (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "household delete" on person_profiles for delete to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));

create policy "household read" on household_profiles for select to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "household insert" on household_profiles for insert to authenticated
  with check (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "household update" on household_profiles for update to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'))
  with check (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
