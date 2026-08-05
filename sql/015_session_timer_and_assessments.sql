-- Stage 5 (Feature_Roadmap.md): session timer + fitness assessments + the
-- post-workout questionnaire, per Feature_Addendum_2.md. One workout_sessions
-- table, not a separate system per feature -- session_type distinguishes a
-- normal training day, an off-schedule (travel) session, a Couples Harmony
-- session, or a fitness assessment. This is the shared dependency Off-
-- Schedule Workout Planner, Couples Harmony Workouts' interval
-- harmonization, and the post-workout questionnaire below all assume exists.
--
-- Refinement over the addendum's literal "suggested shape": it names
-- `linked_exercise_id or linked_plan_block_id` but a completed assessment
-- needs to record which assessment_definitions row it tested, which neither
-- of those FKs can point at. Added `linked_assessment_definition_id`
-- explicitly rather than overloading linked_exercise_id with the wrong FK
-- target.

create table if not exists assessment_definitions (
  id                  uuid primary key default gen_random_uuid(),
  household_id        uuid references households(id) on delete cascade, -- null = system-seeded/global, same pattern as exercises/ingredients/recipes
  name                text not null,
  protocol_description text,
  test_type           text not null check (test_type in ('amrap', 'to_failure', 'max_weight', 'distance', 'timed')),
  unit                text not null check (unit in ('reps', 'kg', 'km', 'seconds')),
  equipment_required  text[] not null default '{}',
  visibility          text not null default 'community' check (visibility in ('private', 'household', 'community')),
  source              text not null default 'user' check (source in ('system-seeded', 'user', 'community')),
  created_by          uuid references auth.users(id),
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now()
);

create index if not exists assessment_definitions_household_idx on assessment_definitions (household_id);

create table if not exists workout_sessions (
  id                              uuid primary key default gen_random_uuid(),
  household_id                    uuid not null references households(id) on delete cascade,
  person_key                      text not null,
  session_type                    text not null check (session_type in ('training', 'off_schedule', 'couples_harmony', 'assessment')),
  linked_exercise_id              uuid references exercises(id),
  linked_plan_block_id            uuid references plan_blocks(id),
  linked_assessment_definition_id uuid references assessment_definitions(id),
  mode                            text check (mode in ('amrap', 'for_time', 'straight_sets', 'timed_hold')),
  target_duration_seconds         int,
  target_rounds                   int,
  start_time                      timestamptz,
  end_time                        timestamptz,
  completed_rounds                int,
  completed_reps                  int,
  distance                        numeric, -- assumed km for now, matching the 1km run assessment example; revisit if a different unit is needed later
  result_value                    numeric, -- generic result for assessment types not covered by rounds/reps/distance (e.g. max_weight in kg)
  created_at                      timestamptz not null default now(),
  updated_at                      timestamptz not null default now()
);

create index if not exists workout_sessions_household_idx on workout_sessions (household_id, person_key);
create index if not exists workout_sessions_type_idx on workout_sessions (session_type);
create index if not exists workout_sessions_assessment_idx on workout_sessions (linked_assessment_definition_id);

-- perceived_effort/physical_state/emotional_state deliberately share one
-- vocabulary with Stage 6's not-yet-built "How am I feeling" daily check-in
-- (per the addendum: "one mood vocabulary across the app, used in two
-- contexts, not a second one invented"). No existing scale to reuse in the
-- live app yet (checked -- nothing there), so this migration is what defines
-- it for both features going forward: a plain 5-point qualitative scale.
create table if not exists workout_feedback (
  id               uuid primary key default gen_random_uuid(),
  session_id       uuid not null references workout_sessions(id) on delete cascade,
  perceived_effort int check (perceived_effort between 1 and 10),
  physical_state   text check (physical_state in ('great', 'good', 'okay', 'low', 'poor')),
  emotional_state  text check (emotional_state in ('great', 'good', 'okay', 'low', 'poor')),
  notes            text,
  created_at       timestamptz not null default now()
);

create index if not exists workout_feedback_session_idx on workout_feedback (session_id);

alter table assessment_definitions enable row level security;
alter table workout_sessions enable row level security;
alter table workout_feedback enable row level security;

-- assessment_definitions: same read/write pattern as exercises/ingredients/recipes.
create policy "read" on assessment_definitions for select to authenticated
  using (household_id is null or household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "insert own household" on assessment_definitions for insert to authenticated
  with check (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "update own household" on assessment_definitions for update to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'))
  with check (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "delete own household" on assessment_definitions for delete to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));

-- workout_sessions: always household-scoped (no system-seeded rows) -- same
-- approved-member pattern as plan_ticks/plan_entries/person_profiles.
create policy "household read" on workout_sessions for select to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "household insert" on workout_sessions for insert to authenticated
  with check (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "household update" on workout_sessions for update to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'))
  with check (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "household delete" on workout_sessions for delete to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));

-- workout_feedback has no household_id of its own -- follows the parent session.
create policy "read" on workout_feedback for select to authenticated
  using (session_id in (
    select id from workout_sessions where household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved')
  ));
create policy "insert via own session" on workout_feedback for insert to authenticated
  with check (session_id in (
    select id from workout_sessions where household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved')
  ));
create policy "update via own session" on workout_feedback for update to authenticated
  using (session_id in (
    select id from workout_sessions where household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved')
  ))
  with check (session_id in (
    select id from workout_sessions where household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved')
  ));
create policy "delete via own session" on workout_feedback for delete to authenticated
  using (session_id in (
    select id from workout_sessions where household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved')
  ));

-- Seed: the starter assessment set the addendum names explicitly.
insert into assessment_definitions (name, protocol_description, test_type, unit, equipment_required, source, visibility) values
('AMRAP Push-ups (60s)', 'As many push-ups as possible with good form in 60 seconds.', 'amrap', 'reps', array[]::text[], 'system-seeded', 'community'),
('Max Plank Hold', 'Hold a front plank with good form for as long as possible.', 'to_failure', 'seconds', array[]::text[], 'system-seeded', 'community'),
('1km Run Time', 'Run or fast-walk 1km, recording the total time.', 'timed', 'seconds', array[]::text[], 'system-seeded', 'community'),
('Max Kettlebell Deadlift (5 reps)', 'Heaviest kettlebell you can deadlift for 5 clean reps with good form.', 'max_weight', 'kg', array['kettlebells'], 'system-seeded', 'community');
