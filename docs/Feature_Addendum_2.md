# Feature Roadmap Addendum 2 — Session Timer, Fitness Assessments, Post-Workout Questionnaire

Three more features to merge into `Feature_Roadmap.md`. Placement is described by
dependency, not stage number, for the same reason as the last addendum — merge based on
what's already in the current doc, not a fixed position.

**Build order note:** these were requested as onboarding-test / timer / questionnaire, but
the timer is actually the dependency the other two need, not a peer feature — build it
first. See the architecture note below for why all three are really one capability, not
three.

---

## 0. Architecture note: one shared session capability, not three features

Before the individual write-ups — these three requests all boil down to the same underlying
thing: **a tracked workout session**, with different entry points and different data
attached:

- A daily training session is a session.
- An off-schedule (travel) workout is a session.
- A Couples Harmony Workout is a session — and its "interval harmonization" (shared 45s
  work / 15s rest blocks) already implicitly *needs* the timer feature to exist, whether or
  not that dependency was written down before now.
- A fitness assessment (AMRAP push-up test, timed run, max-weight lift) is also a session —
  just one flagged as an assessment, run against a defined protocol, instead of a normal
  training day.
- The post-workout questionnaire is feedback attached to a session that just ended.

Building one `workout_sessions` table with a `session_type` field, instead of separate
timer/assessment/questionnaire systems, means the timer, the auto-filled objective results,
and the subjective questionnaire all work identically whether the session was a normal
Tuesday workout, a hotel-gym off-schedule session, a Couples Harmony session, or a fitness
re-test. One thing to build, four places it pays off.

**Suggested shape:**

```
workout_sessions
  id, household_id, person_key,
  session_type ('training' | 'off_schedule' | 'couples_harmony' | 'assessment'),
  linked_exercise_id or linked_plan_block_id (nullable, depending on session_type),
  mode ('amrap' | 'for_time' | 'straight_sets' | 'timed_hold'),
  target_duration_seconds (for AMRAP time caps), target_rounds (nullable),
  start_time, end_time,
  completed_rounds, completed_reps, distance, result_value (generic — see assessments below),
  created_at

workout_feedback
  id, session_id (FK to workout_sessions),
  perceived_effort (1-10, RPE-style),
  physical_state, emotional_state,   -- reuse the same scale as the existing
                                       -- "How am I feeling" Today-tab input, don't invent a
                                       -- second one
  notes,
  created_at
```

---

## 1. Session timer

**What:** A start/stop timer attached to a workout, so AMRAP-style sessions are timed
properly and a set number of rounds is tracked accurately, instead of relying on memory
after the fact.

**Depends on:** Nothing new beyond the exercise library and activity logging already in the
doc — this is UI/session-execution, not a new data domain.

**Feeds into:** Assessments (#2, most assessment protocols are AMRAP/timed), the
post-workout questionnaire (#3, auto-fills objective results), the Off-Schedule Workout
Planner (ad hoc sessions need timing too), and Couples Harmony Workouts (interval
harmonization's shared work/rest blocks are literally this timer, shared between two
people's screens).

**Suggested placement:** Build alongside or just before whichever stage covers general
exercise/activity logging ("add activity") — it's a natural extension of that feature, and
several other planned features quietly assume it exists.

**Technical design:**
- Start/pause/stop controls; for AMRAP mode, a countdown from `target_duration_seconds`
  with a round/rep counter the user taps to increment during the session.
- For `for_time` mode (e.g. "run 5km, log the time"), a stopwatch instead of a countdown.
- For `straight_sets` mode, optional rest timers between sets rather than one continuous
  clock.
- Writes to `workout_sessions` on completion — `completed_rounds`/`completed_reps`/`distance`
  get populated from what was tracked live, not re-entered afterward.

---

## 2. Standard onboarding fitness assessment (with repeat testing)

**What:** A baseline fitness check at onboarding — AMRAP, to-failure, max weight, distance,
or timed-set style tests — repeated at intervals so progress is visible over time, not just
inferred from the training log.

**Depends on:** The session timer (#1) for any AMRAP/timed protocol to run correctly, the
onboarding survey (as the natural first administration point), and — for scheduling
re-tests — whatever handles the 12-week block progression (re-testing fits naturally at
phase/block boundaries rather than on an arbitrary separate schedule).

**Suggested placement:** Initial test — extend the onboarding flow. Repeat scheduling —
extend the Coach's rolling-block generation, so a new block automatically prompts a re-test
rather than the person having to remember. Progress display — alongside progress pictures
and the Coach's summary dashboard, since "test score trend over time" is the same kind of
visual-progress content those already cover.

**Technical design:**
- `assessment_definitions` — a small catalog: name, protocol description, test_type
  (amrap / to_failure / max_weight / distance / timed), unit (reps / kg / km / seconds),
  equipment_required.
- A completed assessment is just a `workout_sessions` row with `session_type = 'assessment'`
  and a link to which `assessment_definitions` row it was testing — reuses the session/timer
  infrastructure from #1 rather than building parallel logging.
- Starter set worth seeding: AMRAP push-ups (60s), max plank hold, 1km run time, max
  kettlebell deadlift for 5 reps at a sensible starting load. Extendable later.
- Progress view: simple trend per test (e.g. "1km time: 6:40 → 6:12 → 5:58" across three
  tests), not a full analytics dashboard — keep it legible at a glance.

---

## 3. Post-workout questionnaire (optional)

**What:** After a session, an optional prompt — how did it feel physically/emotionally, how
many reps/sets for an AMRAP, how far for a run, etc.

**Depends on:** The session timer (#1), specifically so the objective portion (reps
completed, distance, time) is **auto-filled from what was already tracked live**, and the
person only has to answer the subjective part. Also depends on `content_feedback`/Coach
adaptive-learning already in the doc — this questionnaire is a natural feed into that same
mechanism, not a separate signal.

**Suggested placement:** Wherever the doc covers Coach adaptive learning — this pairs
directly with the existing "content_feedback" idea (recipes/exercises liked or disliked,
with a reason). A hard session that felt terrible is exactly the kind of signal that should
influence what the Coach suggests next, the same way a disliked recipe does.

**Technical design:**
- Writes to `workout_feedback`, linked to the `workout_sessions` row that just completed.
- Physical/emotional state should reuse the same input scale as the existing "How am I
  feeling" Today-tab feature rather than introducing a second, slightly different one —
  one mood vocabulary across the app, used in two contexts (daily check-in, post-workout).
- Genuinely optional — skippable without friction, since forcing it after every session is
  exactly the kind of thing that turns into an ignored nag screen.
- Perceived effort as a simple 1–10 (RPE-style) scale is worth including even though it
  wasn't explicitly requested — it's the single most useful number for the Coach's
  progression logic (Rolling Plan Blocks) to know whether to hold, increase, or back off
  next block, and it's a one-tap input, not a burden.
