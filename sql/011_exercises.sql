-- Stage 2 (Feature_Roadmap.md): Exercise Library Core.
-- exercises is a REUSABLE movement library, distinct from plan_blocks: this
-- table holds the exercise DEFINITION (what it is, how to do it, safety
-- notes); weight/sets/reps/progression stay in plan_blocks, which will
-- eventually reference exercise_id instead of embedding full instructions
-- (last Stage 2 checklist item -- not part of this migration).
--
-- household_id is nullable on purpose: null = system-seeded/global (visible
-- to every household), non-null = a household's own private exercise. This
-- mirrors the visibility/source columns' documented values (private/
-- household/community, system-seeded/user/community) rather than forcing
-- every row into one household the way plan_blocks/plan_entries/
-- person_profiles do -- those are always per-household data, this is a
-- shared reference library.

create table if not exists exercises (
  id                     uuid primary key default gen_random_uuid(),
  household_id           uuid references households(id) on delete cascade,
  name                   text not null,
  category               text not null check (category in ('strength', 'cardio', 'mobility', 'warmup', 'breathing', 'stretching')),
  muscle_groups          text[] not null default '{}',
  equipment_required     text[] not null default '{}',
  space_requirement      text[] not null default '{}',
  difficulty_level       text check (difficulty_level in ('beginner', 'intermediate', 'advanced')),
  instructions           text,
  contraindication_tags  text[] not null default '{}', -- informational only; see Feature_Roadmap.md safety note before building exclusion logic
  target_area            text[] not null default '{}', -- lower_back / feet / neck / shoulders / hips / general -- for warmup/breathing/stretching, Stage 6
  parent_exercise_id     uuid references exercises(id),
  visibility              text not null default 'community' check (visibility in ('private', 'household', 'community')),
  source                  text not null default 'user' check (source in ('system-seeded', 'user', 'community')),
  created_by              uuid references auth.users(id),
  created_at              timestamptz not null default now(),
  updated_at              timestamptz not null default now()
);

create index if not exists exercises_category_idx on exercises (category);
create index if not exists exercises_household_idx on exercises (household_id);

alter table exercises enable row level security;

-- Read: system-seeded/community rows (household_id is null) are visible to
-- every authenticated user; household-private rows only to that household's
-- approved members. Write: only ever your own household's rows -- regular
-- users can't touch household_id-null system rows via RLS, only migrations
-- (service role) can.
create policy "read" on exercises for select to authenticated
  using (
    household_id is null
    or household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved')
  );
create policy "insert own household" on exercises for insert to authenticated
  with check (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "update own household" on exercises for update to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'))
  with check (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "delete own household" on exercises for delete to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));

-- Seed: the exercises already defined in the live plan_blocks seed data
-- (Chris's kettlebell circuit, Martina's band/kettlebell/cardio progression),
-- ported like-for-like as reusable definitions -- weight/sets/reps stay in
-- plan_blocks, not duplicated here. system-seeded/community/no household, so
-- they're visible to every future household, not just this one.

-- Kettlebell Swing is the parent of Sumo Deadlift -- the actual substitution
-- already made manually for Chris's back (his plan uses only the sumo
-- deadlift; Martina's plan uses the swing directly, phases 2-3).
with swing as (
  insert into exercises (name, category, muscle_groups, equipment_required, difficulty_level, instructions, contraindication_tags, source, visibility)
  values (
    'Kettlebell Swing', 'strength', array['glutes', 'hamstrings', 'lower_back', 'shoulders'], array['kettlebells'], 'intermediate',
    'Stand with feet shoulder-width apart, kettlebell on the floor in front of you. Hinge at the hips to grip the handle, hike it back between your legs, then drive your hips forward explosively to swing the kettlebell to chest height with straight arms. Let it swing back down and repeat the hip-hinge motion.',
    array['lower_back'], 'system-seeded', 'community'
  )
  returning id
)
insert into exercises (name, category, muscle_groups, equipment_required, difficulty_level, instructions, contraindication_tags, parent_exercise_id, source, visibility)
select
  'Kettlebell Sumo Deadlift', 'strength', array['glutes', 'hamstrings', 'quads'], array['kettlebells'], 'beginner',
  'Stand with feet wider than shoulder-width, toes turned out, kettlebell on the floor between your feet. Hinge at the hips and bend your knees to grip the handle with both hands, keeping your back flat and chest up. Drive through your heels to stand, squeezing your glutes at the top, then lower back down with control.',
  array[]::text[], id, 'system-seeded', 'community'
from swing;

insert into exercises (name, category, muscle_groups, equipment_required, difficulty_level, instructions, contraindication_tags, source, visibility) values
('Kettlebell Box Goblet Squat', 'strength', array['quads', 'glutes'], array['kettlebells'], 'beginner',
 'Hold a kettlebell close to your chest with both hands. Stand in front of a box or bench at squat depth. Squat down until you lightly touch the box, keeping your chest up and knees tracking over your toes, then stand back up.',
 array[]::text[], 'system-seeded', 'community'),

('Kettlebell Seated Halo', 'strength', array['shoulders', 'core'], array['kettlebells'], 'beginner',
 'Sit on a bench or the floor holding a kettlebell by the horns at chest height. Slowly circle the kettlebell around your head, keeping your core braced, then reverse direction.',
 array[]::text[], 'system-seeded', 'community'),

('Front Plank', 'strength', array['core'], array[]::text[], 'beginner',
 'Support your body on your forearms and toes, keeping a straight line from head to heels. Brace your core and hold, avoiding letting your hips sag or pike up.',
 array['lower_back'], 'system-seeded', 'community'),

('Treadmill Walk', 'warmup', array[]::text[], array['treadmill'], 'beginner',
 'Walk at an easy, comfortable pace to raise your heart rate and warm up your muscles before training.',
 array[]::text[], 'system-seeded', 'community'),

('Treadmill Interval Walk/Run', 'cardio', array[]::text[], array['treadmill'], 'intermediate',
 'Alternate between faster and slower paces on the treadmill in timed intervals, as specified in your session.',
 array[]::text[], 'system-seeded', 'community'),

('Band Squat', 'strength', array['quads', 'glutes'], array['resistance_bands'], 'beginner',
 'Stand on a resistance band with feet shoulder-width apart, holding the ends at shoulder height. Squat down keeping your chest up, then stand back up against the band''s resistance.',
 array[]::text[], 'system-seeded', 'community'),

('Band Row', 'strength', array['back', 'shoulders'], array['resistance_bands'], 'beginner',
 'Anchor a resistance band at chest height. Hold the ends with arms extended, then pull your elbows back, squeezing your shoulder blades together.',
 array[]::text[], 'system-seeded', 'community'),

('Wall/Knee Push-up', 'strength', array['chest', 'shoulders', 'triceps'], array[]::text[], 'beginner',
 'Perform a push-up against a wall or with your knees on the floor instead of a full plank position, to reduce the load while building strength.',
 array[]::text[], 'system-seeded', 'community'),

('Step-up', 'strength', array['quads', 'glutes'], array[]::text[], 'beginner',
 'Step up onto a sturdy step or box with one foot, driving through the heel to bring your other foot up to meet it, then step back down. Alternate legs.',
 array[]::text[], 'system-seeded', 'community'),

('Easy Cardio (Walk/Bike)', 'cardio', array[]::text[], array[]::text[], 'beginner',
 'Maintain an easy, steady pace on a treadmill or stationary bike for the prescribed duration.',
 array[]::text[], 'system-seeded', 'community'),

('Cardio Intervals (Walk/Bike)', 'cardio', array[]::text[], array[]::text[], 'intermediate',
 'Alternate between easy and moderate/faster effort in timed blocks, on a treadmill or stationary bike, as specified in your session.',
 array[]::text[], 'system-seeded', 'community');
