# Feature Roadmap — Version History

Changelog for `Feature_Roadmap.md`. Bump the version at the top of that file whenever this
history gets a new entry.

---

## v1.13 — 2026-08-05

Implemented Stage 5's session timer, mirroring the schema-first/UI-deferred pattern used for
Stages 2 and 3.

- **New tables** (`sql/015_session_timer_and_assessments.sql`): `workout_sessions` (always
  household-scoped, unlike the shared-library tables), `assessment_definitions` (nullable
  `household_id`, same system-seeded/global pattern as exercises/ingredients/recipes),
  `workout_feedback`. Added `linked_assessment_definition_id` as a refinement over the
  addendum's literal suggested shape, since a completed assessment needs to record which
  `assessment_definitions` row it tested and neither of the addendum's two named FKs could
  point there.
- **Seeded** the 4 starter assessments the addendum names. Caught and fixed one inconsistency
  before applying: "1km Run Time" is a *timed* test — the tracked result is time, so its unit
  is `seconds`, not `km` (km is the fixed protocol parameter, not what's measured).
- **Same-day fix** (`sql/016_fix_workout_feedback_uniqueness.sql`): `workout_feedback` needed a
  unique constraint on `session_id` (one feedback row per session) for
  `upsertWorkoutFeedback()`'s `onConflict` to work at all — missed in the first pass, caught
  before it could fail at runtime rather than after.
- Added `window.SupaClient.startWorkoutSession()` / `updateWorkoutSession()` /
  `fetchWorkoutSessions()` / `fetchAssessmentDefinitions()` / `upsertWorkoutFeedback()`.
- **Deferred, consistent with the Exercise/Recipe browsers**: the actual timer widget UI
  (start/pause/stop, AMRAP countdown, stopwatch, rest timers), onboarding integration for the
  fitness assessment, and the post-workout questionnaire's prompt flow — all need either the
  compiled-bundle pipeline or the timer widget to exist first.
- Verified: JS syntax check, clean headless boot (zero console errors), live query confirming
  all 4 assessments seeded correctly.

## v1.12 — 2026-08-05

The missing "Addendum 2" surfaced — `docs/Feature_Addendum_2.md` — and it turned out to matter:
Chris expected it wouldn't add anything new, but it introduced two genuinely new Stage 5 items
that v1.11's reconstruction hadn't captured, plus corrected/resolved the placeholder from that
reconstruction.

- **New: Session timer** — one `workout_sessions` table (not a per-feature timer), covering
  AMRAP/for-time/straight-sets/timed-hold modes. Explicitly the shared dependency for the next
  item, Off-Schedule Workout Planner, and Stage 6's Couples Harmony Workouts interval
  harmonization — moved to build *before* all three in reading order.
- **New: Standard onboarding fitness assessment, with repeat testing** — `assessment_definitions`
  catalog, reuses the session timer rather than parallel logging, initial test ties to Stage 1
  onboarding, repeat-test scheduling ties to Rolling Plan Blocks, progress display ties to the
  Coach dashboard and Stage 6 progress pictures (all three cross-referenced from their existing
  bullets).
- **Corrected: Post-workout questionnaire** — replaces the placeholder reconstruction merged in
  v1.11. Real schema: `workout_feedback` (session_id FK to `workout_sessions`, perceived_effort
  1–10 RPE, physical_state, emotional_state, notes). Resolves the overlap flagged in v1.11:
  Stage 6's "How am I feeling" input is a **distinct** general daily check-in that intentionally
  **shares one mood vocabulary** with this workout-specific one, not the same feature and not two
  independently-invented scales.
- Off-Schedule Workout Planner's dependency list updated to include the session timer.

## v1.11 — 2026-08-04

Merged `Feature_Addendum_4.md` (voice/text enrichment for a post-workout questionnaire) and
`Feature_Addendum_5.md` (generalizing that into a universal voice/text Coach input) into Stage 5.

- **Gap flagged, not resolved**: both addenda extend a "post-workout questionnaire" and
  `workout_feedback` table supposedly defined in a prior "Addendum 2" — that document was never
  actually committed to this repo (third instance of the referenced-but-missing-source pattern
  this project has hit, after `HANDOFF.md` and the competitive-landscape doc). The merged
  roadmap entry is reconstructed from what Addendum 4 says about extending it, explicitly
  flagged for Chris to confirm, and cross-referenced against Stage 6's existing "How am I
  feeling" input in case the two turn out to be the same feature.
- **Universal voice/text Coach input** (Stage 5) — a shared text/microphone component for
  anywhere the Coach is invoked, first applied to recipe suggestions alongside the existing
  dropdown filters (additive, not a replacement). Includes an explicit safety note: free text
  never bypasses the hard-exclusion allergy/contraindication filters, regardless of input mode.
- **Post-workout questionnaire + voice/text enrichment** (Stage 5) — on-device-only transcription
  (never a cloud STT API, for cost and GDPR reasons), a small Haiku extraction pass into
  `workout_feedback` (new `raw_note`/`note_source` columns), same privacy treatment as the
  existing progress-photos note.

## v1.10 — 2026-08-04

Started Stage 3 (Recipe System Core), mirroring Stage 2's approach exactly, plus a real live UX
complaint that fed directly into the schema design.

- **Three new tables** (`sql/014_recipes_and_ingredients.sql`): `recipes` (per-recipe metadata,
  `household_id` nullable like `exercises`), `ingredients` (a reusable, searchable catalog — same
  design principle as `exercises`, and the actual enabler of the multiselect/search request
  below), `recipe_ingredients` (the join table fulfilling the roadmap's original
  "ingredients, structured not a blob" requirement).
- **Seeded from real hardcoded data**: 47 ingredients from the app's existing `FOOD_INFO`
  constant, 9 breakfast recipes from `RECIPES` — the same "hardcoded, needs to become data"
  situation `plan_blocks` and the exercise library were both in. Dinner recipes deliberately not
  seeded (they're flexible templates with built-in alternatives or non-ingredient placeholders
  like `Treat`/`Ate out` — forcing them into fixed lists would misrepresent them).
  `calorie_estimate` on each seeded recipe is computed from its linked ingredients and matches
  the original hardcoded sums exactly.
- **New requirement, per Chris**: the current Meals-tab meal-builder (one category-scoped
  single-select dropdown per row) is flagged as genuinely cumbersome — whatever replaces it needs
  a searchable multiselect against the `ingredients` catalog instead. Documented as a Stage 3
  requirement; not built yet (needs the compiled-bundle edit pipeline, deferred like the exercise
  browser).
- Added `window.SupaClient.fetchRecipes()` / `fetchIngredients()` (plain-script edit, verified
  clean boot).
- Added the intake mechanism for the broader recipe library: `docs/recipe_library_template.csv` +
  `docs/recipe_ingredients_template.csv` (two linked files — metadata vs. the long/relational
  ingredients-per-recipe list) + `docs/recipe_library_template_guide.md`, including a full
  reference list of the 47 already-seeded ingredient names so new entries reuse consistent
  spelling.

## v1.9 — 2026-08-04

Added the intake mechanism for the broader exercise library (bodyweight, free weights, gym
machines, calisthenics, yoga, pilates, physical-therapy-style — Chris's stated eventual goal):
`docs/exercise_library_template.csv` (fillable, one row per exercise, four example rows
demonstrating the `movement_family` pattern — including one that joins the `squat` family
already live in the database) plus `docs/exercise_library_template_guide.md` (column reference
and, most importantly, a worked explanation of `movement_family` vs. `parent_exercise_name` —
the exact distinction that needed a same-day fix in v1.8). Added a Stage 2 checklist item
tracking this as not-yet-started, waiting on Chris.

## v1.8 — 2026-08-04

Chris reinforced a design requirement before Stage 2 went further: individual exercises within
a workout day must be independently interchangeable — e.g. a barbell/dumbbell/kettlebell sumo
deadlift should each be their own distinct row, but swappable for the same workout slot.

- **New fields** (`sql/012_exercise_interchangeability.sql`): `movement_family` (equipment-
  agnostic grouping tag — `squat`, `cardio_interval`, etc.) and `discipline` (cross-cutting
  labels like `calisthenics`/`yoga`/`pilates`, kept separate from `category` per Chris's
  explicit choice — an exercise can be `category: 'stretching'` and `discipline: ['yoga']`
  simultaneously).
- **Same-day correction** (`sql/013_fix_movement_family_naming.sql`): 012's first backfill
  mistakenly grouped Kettlebell Swing and Kettlebell Sumo Deadlift under one equipment-coupled
  family (`kb_hip_hinge`) — caught when Chris asked "does barbell vs. dumbbell vs. kettlebell
  sumo deadlift fit the new schema?" and the equipment-baked-into-the-name answer was clearly
  wrong. Swing and Sumo Deadlift are different movement patterns whose real relationship is
  already `parent_exercise_id` (safety substitution), not equipment interchangeability — each
  now has its own equipment-agnostic family (`swing`, `sumo_deadlift`).
- **New Stage 2 requirement documented** (not built yet): the deferred `plan_blocks`-references-
  `exercise_id` refactor needs a slot-based session structure — one `exercise_id` per slot, not
  the current collapsed-text-blob segments — or per-exercise swapping can't work.

## v1.7 — 2026-08-04

Started Stage 2 (Exercise Library Core), scoped to its two lowest-risk items — schema and seed
data — with the browser UI and the `plan_blocks`-references-`exercise_id` refactor explicitly
deferred (real app UI needs the compiled-bundle edit pipeline and deserves a UX pass with
Chris first; the refactor is premature before either a browser view or Coach-generation flow
exists to benefit from it).

- New `exercises` table (`sql/011_exercises.sql`), applied to the live project. Unlike
  `plan_blocks`/`plan_entries`/`person_profiles`, `household_id` is **nullable** — `null` means
  system-seeded/global (visible to every household), matching the doc's own visibility/source
  design rather than forcing this shared reference library into a household-scoped shape.
- Seeded 12 exercises from the actual live `plan_blocks` data (Chris's kettlebell circuit,
  Martina's band/kettlebell/cardio progression) — including a real `parent_exercise_id` link
  from Kettlebell Sumo Deadlift back to Kettlebell Swing, encoding the back-safety substitution
  already made manually for Chris as actual linked data.
- Added `window.SupaClient.fetchExercises()` to the auth-gate script (plain-script edit, no
  bundle risk) — plumbing for whichever browser UI/Coach feature reads this table first, without
  committing to that feature's design yet.
- Verified: JS syntax check, clean headless boot (zero console errors), and a live query
  confirming all 12 rows landed with the parent link intact.

## v1.6 — 2026-08-04

Closed two loose ends before starting Stage 2:

- **Tension/discomfort areas** (Stage 1) — explicitly re-scoped to ship together with Stage 6's
  new profile-editing UI rather than as a standalone add now, since nothing reads it until the
  warm-up-matching logic exists.
- **New item, per Chris:** "Edit onboarding answers after initial completion" (Stage 1) — flagged
  as safety-relevant, not just UX: injuries and allergies feed the hard-exclusion filtering
  planned for Stage 2/3, so stale answers after a medication/dosage change or a new injury
  silently undermine that guarantee. Noted that the backend already supports this for free
  (`upsertPersonProfile`/`upsertHouseholdProfile` are upsert-based) — only a UI entry point is
  missing. Added the corresponding Stage 6 checklist item ("Edit onboarding/profile answers UI")
  as the home for all three related items (reopen the survey, tension/discomfort, general
  editing). Also added a bullet to the existing allergy/contraindication safety note connecting
  data freshness to the hard-filter guarantee.

## v1.5 — 2026-08-04

`docs/couples_fitness_wellness_app_landscape.md` — the source document `Competitive_Landscape_
Addendum.md` supplements — was added to the repo (it was missing when v1.4 merged the
addendum; see that entry below). Read in full and cross-checked against the addendum's
citations: §8.4 ("Couple-Oriented Recovery"), §8.6 ("Relationship-Sensitive Motivation"), and
the §10–11 phasing description (nutrition as Phase 4, after gamification/Phase 2 and recovery/
Phase 3) all verified accurate against the actual text. No corrections needed to the addendum.

One addition merged from the source doc itself, not already captured via the addendum: **Stage
6** — added a bullet under Couples Harmony Workouts for per-partner exercise variants within
the same session (§8.1's "shared but personalised training," flagged there as the single
biggest unresolved gap across every competitor reviewed). No new infrastructure needed — reuses
Stage 2's existing `parent_exercise_id` field, the same mechanism already used manually for
Chris's sumo-deadlift-instead-of-swing back substitution.

## v1.4 — 2026-08-04

Merged two new docs Chris added directly to the repo: `Feature_Addendum_3.md` (joint warm-up/
breathing/stretching, a permanent no-stakes design constraint, a brand-voice note) and
`Competitive_Landscape_Addendum.md` (competitive research supplementing a `couples_fitness_
wellness_app_landscape.md` document that is **not present in this repo** — section references
like §8.4/§8.6/§10–11 in the addendum point to it and couldn't be verified against the source).

- **Stage 6** — generalized the "bookend recovery" bullet under Couples Harmony Workouts into
  "Joint warm-up, breathing & stretching," available on any couples session (not just the
  weekly Harmony Workout), symptom-targeted rather than generic, explicitly not a mindfulness
  program.
- **Stage 2** — extended the exercise data model's `category` field with `warmup`/`breathing`/
  `stretching`, added a `target_area` tag. No new table.
- **Stage 1** — added an open (not yet implemented) "tension/discomfort areas" onboarding
  question, deliberately kept separate from the injuries/medical field, to feed the Stage 6
  feature above.
- **New permanent design constraint**: no stakes, wagers, or penalty mechanics, anywhere, ever
  — added alongside the existing allergy/privacy notes. Corrected `Competitive_Landscape_
  Addendum.md` §4, which had originally framed this as "opt-in if ever added" — that framing is
  superseded.
- **Brand_Identity_Marketing.md** — added a Voice & tone note (recovery content stays in the
  app's direct/practical register, not wellness-app vocabulary) and refreshed a stale §6
  cross-reference to item 0.4's actual status.
- **Competitive_Landscape_Addendum.md** — marked its own "recovery/mindfulness content has no
  presence in Feature_Roadmap.md" observation as resolved, pointing to where it landed.

## v1.3 — 2026-08-03

Implemented Stage 1's onboarding survey (first pass, per Chris's steer to prioritize
implementation over an exhaustive final question set):

- New tables `person_profiles` (per household_id + person_key) and `household_profiles` (per
  household_id), `sql/010_onboarding_profiles.sql`, applied to the live project. Same
  approved-member RLS pattern as the other household-scoped tables. Both carry a
  `raw_answers jsonb` column so future questions don't need a migration until worth promoting
  to a typed column.
- Survey UI added as a new gate in the auth-gate script (after the health disclaimer, before the
  app), covering goals, body data, equipment, space/environment, allergies, injuries, training
  frequency, cuisine preferences, cook time, meal-prep style, and the two household-level
  questions (who cooks, cooking for kids). Every field optional; "Skip for now" re-prompts next
  browser session (sessionStorage) rather than never asking again, since there's no in-app place
  yet to reopen the survey.
- Simplification from the original bullet list: allergies are one shared field, not separate
  training-side and food-side copies — the doc listed it twice; storing it twice would just be
  the same data duplicated.
- Checked off Stage 0's "both household members signed in" line — confirmed via
  `household_members` row count (2) while applying this migration.
- Verified: JS syntax check on both plain `<script>` blocks, and a clean headless-browser boot
  with zero console errors. Did not simulate the survey screen itself end-to-end (would need a
  real signed-in session) — code-reviewed instead, consistent with how the disclaimer gate was
  verified in v1.1's session.

## v1.2 — 2026-08-03

Merged Chris's addendum ("Progress Pictures, Off-Schedule Planner, Milestones & Sharing") — four
new features, placed by dependency rather than by re-copying stage numbers, per the addendum's
own instruction:

- **Joint progress pictures** (Stage 6) — depends only on auth/household/Storage, already in
  place, so it doesn't block on anything else in the doc. Client-side compression, mandatory
  EXIF/GPS stripping on upload, and private-by-default household-scoped storage specified as
  requirements, not options.
- **Off-Schedule Workout Planner** (Stage 5, nested under Coach Intelligence) — an extension of
  the Coach's suggestion logic, not a separate system, so it's a sub-item there rather than its
  own stage. Includes the `situational_workout_templates` cross-household caching design.
- **Milestones & badges** (Stage 6, right after progress pictures) — sequenced after progress
  pictures specifically so shareable exports can include a before/after, though the badge
  mechanic itself only depends on already-early logged data.
- **Social sharing**, split across two placements per its own two tiers: the web/Web-Share-API
  tier ships alongside Milestones & badges (Stage 6); native share-sheet posting (Instagram
  Stories, TikTok, etc.) is scoped in Stage 7 alongside the Expo port, since it isn't achievable
  well from a web page.
- Added a **Privacy note: progress photos and shareable exports** section, adjacent to (not
  replacing) the existing allergy/contraindication safety note — same hard-boundary principle,
  applied to photo/location/sharing data instead of health-safety data.

## v1.1 — 2026-08-03

Reconciliation pass — the doc was originally drafted in a separate chat from the one doing the
implementation work, so it didn't reflect what had actually shipped. Changes:

- **Stage 0** checkboxes corrected to match reality: auth, RLS lockdown, plan-as-data, Supabase
  wiring, sign-in UI, and the in-app health disclaimer are done. Privacy Policy/ToS marked `[~]`
  (drafted, not published — placeholders need Chris's input). Anthropic ZDR confirmation remains
  open (needs Chris's action via the Anthropic Console, not verifiable from code). "Both
  household members signed in" left open pending confirmation.
- **Added Stage 0.5** (Household Membership Hardening) — password-default sign-in and the
  join-approval flow (`household_members.status`, `approve_member`/`reject_member`) were built
  after this doc's first draft and had no home in it. Carries forward the flagged-open gap: no
  allow-list on `create_household()`.
- **Moved Data export (CSV/JSON)** from Stage 0 to Stage 1, matching `Product_Roadmap.md`'s
  original scoping — not a second-household safety blocker the way auth/RLS/plan-as-data are.
- **Expanded "Account security hardening"** (Stage 1) with explicit scope: forgot-password reset
  link, in-app password change, in-app 2FA control, and future third-party sign-in (Google,
  Strava, etc.). Noted that magic-link sign-in already provides an implicit recovery path today.
- **Resolved hero-feature ambiguity** — both the Couple Portion Splitter (Stage 4) and Couples
  Harmony Workouts (Stage 6) are hero features; each now cross-references the other. Also
  corrected `Product_Roadmap.md` §5, which previously called the Portion Splitter "the" hero
  differentiator (singular).
- Added the `[x]` / `[ ]` / `[~]` legend to the "How to use this" section.
- Added this version-history page.

## v1.0 — 2026-08-03

Initial draft, authored by Chris in a separate chat from the implementation session. Established
the Stage 0–8 structure and the "supersedes `Product_Roadmap.md`'s phase tables for day-to-day
tracking" convention.
