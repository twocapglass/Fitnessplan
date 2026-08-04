-- Correction to 012's movement_family backfill, same day. Chris clarified
-- the intended meaning: movement_family groups the SAME movement across
-- DIFFERENT equipment (e.g. a future barbell/dumbbell/kettlebell sumo
-- deadlift would all share 'sumo_deadlift') -- it must not bake the
-- equipment into the family name itself.
--
-- 012 got this wrong for the hip-hinge pair: it used 'kb_hip_hinge' (equipment
-- baked in) and grouped Kettlebell Swing with Kettlebell Sumo Deadlift under
-- it. Swing and Sumo Deadlift are actually different movement patterns
-- (ballistic vs. controlled hip hinge) -- their real relationship is the
-- safety-substitution one already captured by parent_exercise_id (Sumo
-- Deadlift's parent is Swing), not an equipment-interchangeability one.
-- Reusing movement_family for that too was redundant with parent_exercise_id
-- and would mis-group a future "Barbell Swing" alongside "Barbell Sumo
-- Deadlift" as if they were equipment variants of the same movement.

update exercises set movement_family = 'sumo_deadlift' where name = 'Kettlebell Sumo Deadlift';
update exercises set movement_family = 'swing' where name = 'Kettlebell Swing';
