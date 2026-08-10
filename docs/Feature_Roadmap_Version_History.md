# Feature Roadmap — Version History

Changelog for `Feature_Roadmap.md`. Bump the version at the top of that file whenever this
history gets a new entry.

---

## v1.19 — 2026-08-10

Built onboarding integration for the fitness assessment — the next unblocked Stage 5 piece
after v1.16–v1.18 (repeat-test scheduling and the progress trend view stay blocked on Rolling
Plan Blocks and Stage 6, neither of which exist yet).

- After a successful profile save in the Stage 1 onboarding survey, a new "One more thing" step
  offers a baseline fitness test. Declining ("Skip for now") or the survey's own top-level skip
  both just finish onboarding normally — genuinely optional, not a second nag layered on the
  first.
- **Reuses the timer widget's running/finish/feedback screens wholesale rather than building a
  parallel flow** — an assessment is just a `workout_sessions` row with
  `session_type='assessment'` and `linked_assessment_definition_id` set, so `openRunning()`,
  `finishSession()`, and `openFeedbackPrompt()` needed zero changes. New code is only: a picker
  screen (fetches `assessment_definitions`, one card per test), a `test_type` → timer-`mode` map
  (`amrap`→amrap, `to_failure`/`timed`→the two open-stopwatch modes, `max_weight`→no timer at
  all, a direct single-number entry screen instead), and an AMRAP-specific time-cap confirm step
  (defaults to 60s, editable, since `assessment_definitions` has no target-duration column of
  its own).
- **Also reachable outside onboarding**: a "Take a fitness assessment instead" link on the
  regular Start Workout setup screen opens the same picker — not required for this item, but a
  small addition that gives ad hoc repeat-testing today rather than waiting on Rolling Plan
  Blocks to automate it.
- **Cross-script handoff**: the onboarding survey lives in the auth-gate script, the assessment
  picker in the timer-widget script — two independent IIFEs. Bridged with a minimal public hook,
  `window.CadenceWorkoutTimer.openAssessmentPicker()`, called via `setTimeout` after `onDone()`
  closes the auth gate (so the app underneath is already usable regardless of what the person
  picks). `openAssessmentPicker()` re-fetches membership itself if `householdId`/`personKey`
  aren't set yet, removing any dependency on the two scripts' independent auth-state-change
  listeners resolving in a particular order.
- **Verification required a third-party stub, not just the existing `window.SupaClient` mock**:
  the auth-gate script always overwrites `window.SupaClient` itself on load (built from a real
  Supabase client), so testing the *real* onboarding code path — not a reimplementation of it —
  needed `window.supabase.createClient` stubbed with a minimal Postgrest-style query-builder
  mock, driving the full disclaimer → survey → save → baseline prompt → picker → running →
  finish → feedback chain through actual Playwright clicks. All 4 `test_type`s verified this way
  (`node --check`, zero console errors, zero unexpected calls).
- **Two testing-methodology bugs caught and fixed along the way, not app bugs**: (1) an early
  version of the query-builder mock's `.then()` invoked the callback but didn't return a real
  Promise, so chained `.then()` calls in the real code silently resolved to `undefined` —
  `getMyMembership()` always returned nothing even with correct stub data, which looked exactly
  like an app bug until traced to the mock; (2) selectors like `div:has-text("Max Kettlebell
  Deadlift") >> button:has-text("Start")` matched the wrong card, since `:has-text()` matches
  *ancestor* containers too (every card's container "contains" every other card's text once you
  count nested divs) — fixed by scoping to `div:has(> div:text-is("exact name"))`, same class of
  issue as the Physical/Emotional row ambiguity in v1.17's test. Both are now written up in the
  `cadence-dc-bundle-editing` memory for next time.
- **A verification-rigor gap in my own process, also caught and fixed**: several earlier splices
  in this session "verified" the untouched DC-bundle prefix against a reference file produced by
  `git show HEAD:index.html > file`, which strips CRLF to LF on this Windows checkout — a
  CRLF-containing search string against that reference silently found nothing, collapsing the
  "prefix identical" check to comparing a near-empty slice and reporting a false positive.
  `git diff --stat` (683 insertions, exactly one intentional deletion, zero unexpected changes
  anywhere in the DC-bundle region) turned out to be the real integrity check the whole time —
  switched to relying on `git diff` directly rather than a hand-rolled byte comparison.

## v1.18 — 2026-08-10

UX refinement to v1.17's perceived-effort input, per Chris's reference image: swapped the
10-button number row for a 5-face tap-to-select picker (easy → maximal).

- Simple flat SVG faces (circle, dot eyes, a curved/straight/angled mouth path, angled
  eyebrows only on the most-strained face) drawn in the app's ink/ground palette — not colour
  emoji, to stay consistent with the Modernist aesthetic. Selected face inverts to a solid
  filled circle with the face still legible in the ground color, matching the reference image's
  selected state exactly.
- Mapped onto the existing `perceived_effort` column's 1–10 range at five representative values
  (2/4/6/8/10) rather than changing the schema — the column still stores a plain 1–10 int either
  way, only the input UI changed.
- Every face carries an `aria-label`/`title` (Very easy / Easy / Moderate / Hard / Maximal
  effort) even though only the two ends show a visible text label, matching the reference image's
  layout while keeping the middle three meaningfully distinguishable for screen readers and
  hover, and for test selectors.
- Re-verified with the same two-layer approach: syntax check, full-app smoke test (unchanged
  result — zero errors, auth-gate unaffected), and the stubbed-`SupaClient` harness updated to
  click the new face buttons by `aria-label` instead of the old number buttons.

## v1.17 — 2026-08-10

Built the post-workout questionnaire UI, the natural next domino after v1.16's timer widget —
same session, continued straight on. Marked `[x]` in Stage 5.

- Hangs directly off the timer widget's Finish screen, exactly as flagged in v1.16: once
  `finishSession()` successfully saves the session, it opens "How did that feel?" in the same
  modal instead of just closing — a tap-to-select RPE row (1–10), Physical/Emotional state rows
  (the shared 5-point great/good/okay/low/poor scale), and an optional free-text note, then Save
  or Skip.
- **Genuinely skippable in the data, not just the UI**: if Save is clicked with nothing selected,
  it behaves exactly like Skip — no `upsertWorkoutFeedback()` call, no pointless all-null
  feedback row written. Partial selections save only the fields actually picked.
- **Testing caught a second real issue, this time in the test itself rather than the app**: an
  initial click-through test used `button:has-text("Good")` to pick a value, but the Physical
  and Emotional rows render the same 5 labels (Great/Good/Okay/Low/Poor), so the selector was
  ambiguous — the resulting payload silently recorded the wrong `physical_state` and no
  `emotional_state` at all, which looked exactly like a real app bug until the selectors were
  scoped to each row via CSS adjacent-sibling (`div:text-is("Physical state") + div >>
  button:text-is("Good")`), at which point the payload came out correct. Worth remembering for
  future click-through tests of this widget: any UI with repeated-label button rows needs
  row-scoped selectors, not text-only ones, or a failure looks identical to a real bug.
- **Verification:** same two-layer approach as v1.16 — `node --check`, a full-app headless
  smoke test (zero console errors, existing auth-gate unaffected, prefix byte-identical to
  `git show HEAD:index.html`), and the stubbed-`SupaClient` harness extended with
  `upsertWorkoutFeedback` and driven through both the filled-in and empty-submit paths.
- **Still not built**: voice/text enrichment on top of the quick-tap default (its own nested
  roadmap item, unchanged) — on-device transcription and a small Haiku extraction call, both
  explicitly out of scope for this pass.

## v1.16 — 2026-08-10

Built the Stage 5 session timer's UI — the "build this first" shared dependency flagged since
v1.13. Marked `[x]` in Stage 5.

- **New `<script>` block appended to `index.html`**, after the existing SupaClient/auth-gate
  script and before `</body>` — a floating "Start workout" trigger (bottom-right, shown once
  signed in with an approved household membership) opens a Modernist-styled overlay: pick a
  mode (AMRAP / For Time / Straight Sets / Timed Hold), set targets, Start. Running screen is
  mode-specific (AMRAP: countdown + tap-to-increment rep counter; For Time/Timed Hold: count-up
  stopwatch; Straight Sets: "Set N of target" with an auto-starting, skippable rest countdown).
  Finish captures the final result and calls `updateWorkoutSession()`.
- **Deliberately built as its own bolted-on overlay, not an edit inside the compiled DC
  bundle** — same architectural choice as the original auth-gate/onboarding overlay (see
  `cadence-dc-bundle-editing` memory). No existing DC tab has a natural home for a running timer
  yet, so this sidesteps the entire risky extract→edit→splice→verify pipeline that a real
  bundle edit would need. The trigger button is a placeholder entry point, not the final
  intended UX — worth linking from inside the Today card later once a bundle edit is worth
  doing.
- **A real bug caught by testing, not by inspection:** the first draft called `buildModal()` in
  both `openSetup()` and `openRunning()` without closing the previous modal first, silently
  stacking two elements with the same `id="workout-timer-modal"` in the DOM. Invisible to a
  human eye (the later element paints on top, same z-index), but a real duplicate-ID/DOM-leak
  bug — every workout session would have left an orphaned hidden overlay behind permanently.
  Fixed by calling `closeModal()` at the top of both functions.
- **Verification:** `node --check` on the extracted JS; a full-app headless Playwright smoke
  test (zero console errors, existing auth-gate overlay unaffected, byte-identical prefix up to
  the insertion point verified against `git show HEAD:index.html`); a second, isolated test
  harness with a stubbed `window.SupaClient` driving actual clicks through both the AMRAP and
  Straight Sets flows end to end (trigger → setup → start → interact → finish → save → modal
  closes → correct `startWorkoutSession`/`updateWorkoutSession` payloads recorded → no orphaned
  duplicate-id elements left in the DOM) — this is what caught the bug above. A real signed-in
  test through actual Supabase auth still needs Chris, same limitation as the original auth-gate
  work (no way to click a real magic-link email from this environment).
- **Still not built** (all now unblocked, explicitly next): pause/resume mid-session, timer
  state surviving a page reload (in-memory only — the started `workout_sessions` row itself is
  safe in the database, but local elapsed-time/rep-count state is not), onboarding integration
  for the fitness assessment, repeat-test scheduling, the progress trend view, and the
  post-workout questionnaire prompt (the Finish screen is the natural hand-off point once built).

## v1.15 — 2026-08-09

Chris resolved all 7 discrepancies flagged in v1.14's addendum-integration pass. Decisions
applied across `Product_Roadmap.md`, `Feature_Roadmap.md`, `Brand_Identity_Marketing.md`,
`Monetization_Model_Addendum.md`, `Cost_Model_Addendum.md`, `AI_Model_Strategy_Addendum.md`,
and `Competitive_Landscape_Addendum.md`:

1. **Pricing:** default to the new €4–7/mo (or couples bundle) pricing everywhere; old $12/mo
   flat assumption in `Brand_Identity_Marketing.md` §4 updated in place (not just flagged).
2. **Tier structure:** exactly one paid tier, all-inclusive — Coach, multi-household, every
   feature. No feature gating above it, ever. "Pro tier for the Coach and multi-household
   features" language in `Product_Roadmap.md` §8 corrected; confirmed, not to re-litigate.
3. **Free-tier scope:** deliberately left **open** — needs real beta feedback before a cap
   mechanism is chosen. Not a gap to fill now; tracked as the top open item in
   `Monetization_Model_Addendum.md`.
4. **AI model tiering:** confirmed two goals, not one — cost optimization *and* provider-outage
   resilience (failover within a tier). Added a concrete open item to
   `AI_Model_Strategy_Addendum.md` for beta-testing Chris's hypothesis that Sonnet-class models
   may be sufficient for every task, including current Tier 3 candidates — needs parallel/A/B
   comparison against flagship models with a "good enough" bar defined up front, not a guess.
5. **Multi-model abstraction layer:** not being pulled forward — slots in wherever the dev
   roadmap naturally reaches it, same sequencing discipline as everything else. Resolved the
   "jump the queue" concern from v1.14.
6. **Nutrola verified and written up** (`Competitive_Landscape_Addendum.md` new §1a): real app,
   2M+ users, does reactive per-partner portion-splitting from a shared recipe via URL import +
   photo recognition. **This is a genuine correction, not just an addition** — the doc's
   "nothing does per-partner macro-correct portion splitting from one shared recipe" claim (§4)
   no longer holds as stated; narrowed to "nothing combines *prescriptive*, macro-target-driven
   splitting with an integrated training-plan coaching loop." Cross-referenced into
   `Feature_Roadmap.md` Stage 4's Portion Splitter item as a differentiation check before that
   stage's build starts. Also verified and properly sourced the Adapty SOIS 2026 ($1.21 install
   LTV, confirmed) and RevenueCat SOSA 2026 (payer LTV $16.44 median — a different metric,
   previously conflated with Adapty's number) benchmarks in `Monetization_Model_Addendum.md`,
   with links.
7. **Currency:** all of this project's own cost/pricing figures converted to EUR at €1 ≈ $1.156
   (2026-08-09 spot rate) — `Cost_Model_Addendum.md`, `Brand_Identity_Marketing.md` §4,
   `AI_Model_Strategy_Addendum.md`'s pricing table, and the Stage 5 post-workout-note cost
   estimate in `Feature_Roadmap.md`. Deliberately left in USD: Apple's Small Business Program
   threshold ($1M/year, a vendor-defined eligibility unit) and the Adapty/RevenueCat benchmark
   figures (direct citations of external report data, not our own costs).

No Stage 0–8 checkbox changed — this was a monetization/cost-strategy resolution pass, not
feature work.

## v1.14 — 2026-08-09

Integrated 4 new addenda Chris dropped in (`AI_Guardrails_Spend_Control_Addendum.md`,
`AI_Model_Strategy_Addendum.md`, `Cost_Model_Addendum.md`, `Monetization_Model_Addendum.md`),
moved into `docs/` from a staging folder. Chain: Monetization → Cost → AI Model Strategy → AI
Guardrails, each explicitly a companion/addition to the previous.

- Updated the Universal voice/text Coach input item (Stage 5) to point at the new 3-tier
  `AI_Model_Strategy_Addendum.md` instead of the old binary Haiku/Sonnet framing in
  `Brand_Identity_Marketing.md`, and flagged it as subject to the new scope-check layer
  (`AI_Guardrails_Spend_Control_Addendum.md` names free-text Coach input as one of its two
  target surfaces).
- Flagged (not resolved) the multi-model-routing tension in the Unscheduled section: this repo
  deprioritizes multi-provider AI routing, while the new AI Model Strategy addendum recommends
  building a provider-agnostic abstraction layer now.
- Did **not** touch Stage 0–8 checklist items themselves — none of the 4 new docs describe
  buildable features, they're monetization/cost/model-strategy addenda, so no `[ ]`/`[x]`
  changed.
- Companion edits in `Product_Roadmap.md` (§6/§7/§8) and `Brand_Identity_Marketing.md` (§4
  cost model, §5 risk table) — see those files' own inline reconciliation notes.
- **Discrepancies surfaced, left for Chris to resolve** (not silently reconciled):
  1. Price point conflict: existing $12/mo flat assumption vs. new €4–7/mo-per-person-or-bundle
     proposal — different currency and number.
  2. "No premium/power-user tier" (new) vs. existing "Pro tier for the Coach and multi-household
     features" MVP-scope language (`Product_Roadmap.md` §8) — may just be terminology, needs
     confirming.
  3. Free-tier cap mechanism: existing docs name a concrete mechanism ("capped at one active
     plan"); the new Monetization addendum only describes the cap behaviorally, no mechanism
     named.
  4. AI cost figures ($111/mo at 1,000 MAU in `Brand_Identity_Marketing.md`) assume a binary
     Haiku/Sonnet split; the new 3-tier model strategy makes that figure stale pending a
     real per-interaction token estimate (open in both old and new docs).
  5. Multi-model routing: "deliberately deprioritized" (existing) vs. "build the
     provider-agnostic abstraction layer now" (new) — narrower ask than un-deprioritizing, but
     worth an explicit confirmation it's not meant to jump the queue.
  6. New Monetization addendum's competitive claims (Nutrola as closest adjacent; Adapty
     SOIS 2026 / RevenueCat SOSA 2026 industry LTV benchmarks) are unsourced, unlike
     `Competitive_Landscape_Addendum.md`'s `<cite>`-tagged claims, and Nutrola doesn't appear
     in that doc at all — worth the same citation rigor before being treated as load-bearing.
  7. Internal unit inconsistency between the two new docs themselves: Monetization addendum
     prices in EUR, Cost Model addendum prices in USD throughout — likely fine (different cost
     categories) but worth a conscious check, not an assumption.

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
