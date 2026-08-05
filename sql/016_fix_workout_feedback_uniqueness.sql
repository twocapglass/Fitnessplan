-- Same-day fix to 015: workout_feedback is one questionnaire response per
-- session (a session that just ended gets asked once), but the table had no
-- constraint enforcing that -- just a regular index on session_id. Caught
-- because window.SupaClient.upsertWorkoutFeedback() uses
-- `upsert(row, { onConflict: 'session_id' })`, which requires a unique (or
-- exclusion) constraint on that column to work at all; without one, Postgres
-- rejects the upsert with "no unique or exclusion constraint matching the
-- ON CONFLICT specification" the first time it's actually called.

alter table workout_feedback add constraint workout_feedback_session_id_key unique (session_id);
