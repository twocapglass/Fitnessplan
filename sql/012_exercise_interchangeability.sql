-- Stage 2 refinement (2026-08-04), per Chris: individual exercises within a
-- workout day need to be independently interchangeable -- e.g. a kettlebell
-- sumo deadlift and a dumbbell sumo deadlift should both be valid options for
-- the same slot. That's a different question from parent_exercise_id (which
-- encodes a safety-driven "easier/harder variant of" relationship, e.g.
-- Kettlebell Swing -> Kettlebell Sumo Deadlift for Chris's back) -- this adds
-- a plain grouping tag so "what else could go in this slot" is a simple
-- query, independent of the safety semantics.
--
-- movement_family: free-text slug shared by exercises that do the same
-- fundamental movement pattern regardless of equipment (e.g. 'squat' for
-- both Kettlebell Box Goblet Squat and Band Squat). Nullable -- not every
-- exercise needs one yet.
--
-- discipline: separate from category (which stays a strength/cardio/mobility/
-- warmup/breathing/stretching axis). discipline is for cross-cutting labels
-- like yoga, pilates, calisthenics, physical_therapy that don't map cleanly
-- onto one category -- an exercise can be category=stretching AND
-- discipline=['yoga'] at the same time. Empty by default; only backfilled
-- below where it's genuinely accurate for the current seed set.

alter table exercises add column if not exists movement_family text;
alter table exercises add column if not exists discipline text[] not null default '{}';

create index if not exists exercises_movement_family_idx on exercises (movement_family);

-- Backfill the 12 rows seeded in 011_exercises.sql. Two deliberate examples
-- of the exact interchangeability Chris described: 'squat' groups Kettlebell
-- Box Goblet Squat with Band Squat (same movement, different equipment);
-- 'cardio_interval' groups Treadmill Interval Walk/Run with Cardio Intervals
-- (Walk/Bike) the same way.
update exercises set movement_family = 'kb_hip_hinge' where name in ('Kettlebell Swing', 'Kettlebell Sumo Deadlift');
update exercises set movement_family = 'squat' where name in ('Kettlebell Box Goblet Squat', 'Band Squat');
update exercises set movement_family = 'row' where name = 'Band Row';
update exercises set movement_family = 'push' where name = 'Wall/Knee Push-up';
update exercises set movement_family = 'step_up' where name = 'Step-up';
update exercises set movement_family = 'cardio_interval' where name in ('Treadmill Interval Walk/Run', 'Cardio Intervals (Walk/Bike)');
update exercises set movement_family = 'cardio_steady' where name = 'Easy Cardio (Walk/Bike)';

update exercises set discipline = array['calisthenics'] where name in ('Wall/Knee Push-up', 'Front Plank');
