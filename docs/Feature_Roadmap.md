# Feature Roadmap — Master Tracker

**Version 1.19** — see [Feature_Roadmap_Version_History.md](./Feature_Roadmap_Version_History.md)
for the changelog.

This is the living, working list of everything left to build, in the order it makes sense to
build it. Supersedes the phase tables in `Product_Roadmap.md` for day-to-day tracking — that
document stays as the strategic narrative (why this order, what's cut and why); this one is
the checklist you actually work through and check off.

**How to use this:** work top to bottom within each stage — items are ordered so nothing
depends on something below it. Check items off as they ship. New ideas get added to the
stage they logically belong to, not tacked onto the end — re-sequence if a new item should
come earlier. `[x]` = done, `[ ]` = not started, `[~]` = partially done (see the item's note
for what's left).

---

## Stage 0 — Foundation (done, except two items needing Chris's action)

> **2026-08-03 reconciliation note:** this stage was drafted in a separate chat from the one that
> did the actual implementation work, so its checkboxes didn't reflect reality. Reconciled below.
> Data export moved to Stage 1 (see note there) to match `Product_Roadmap.md`'s original scoping —
> it's not a second-household safety blocker the way auth/RLS/plan-as-data are, so it doesn't need
> to gate this stage. Household membership hardening (password auth, join-approval) is its own
> stage now — see **Stage 0.5** below — since it was built after this checklist was first written
> and needs its own tracking, not a silent fold-in.

- [x] Enable Supabase Auth (magic-link email)
- [x] Run `sql/002_households_and_auth_step1.sql` (households, household_members, RPC functions)
- [x] Run `sql/001_plan_blocks.sql` (plan-as-data, replaces hard-coded 12-week progression)
- [x] Wire Supabase access into the live DC source, replacing raw `fetch()` calls — implemented as
      `window.SupaClient` inlined in `index.html`'s auth-gate script rather than a separate
      `supabase-client.js` file, since the compiled DC bundle has no module loader (see
      `Technical_Architecture.md` §5)
- [x] Build sign-in UI (password default + magic link second tab, create/join household),
      matching existing Modernist style — see Stage 0.5 for why password became the default
- [x] Both household members signed in, created/joined household — confirmed 2026-08-03 via
      `household_members` row count (2 rows) while applying the Stage 1 migration below
- [x] Run `sql/004_step2_backfill_and_rls_lockdown.sql` (backfill + RLS lockdown)
- [x] In-app health disclaimer — one-time "Before you start" screen, shown post-sign-in/approval,
      gated by a `localStorage` flag so it's shown once per browser
- [~] Privacy Policy, Terms of Service — drafted (`docs/legal/privacy-policy.md`,
      `docs/legal/terms-of-service.md`), **not yet published/linked from the app**. Both have
      bracketed placeholders (`{{OPERATOR_NAME}}`, `{{CONTACT_EMAIL}}`, `{{JURISDICTION}}`) that
      need Chris's input before they're accurate or linkable.
- [ ] Confirm zero-data-retention terms active on the Anthropic API plan in use — **needs Chris's
      action**, not verifiable from code. Anthropic's standard commercial-API policy: inputs/
      outputs aren't used for training by default, retained up to 30 days for abuse-monitoring
      unless a Zero Data Retention (ZDR) agreement is in place — confirming or requesting ZDR
      requires the Anthropic Console or contacting Anthropic directly.

**Exit criterion:** a second household can sign up and use the app without seeing the first
household's data, and the plan renders from data instead of hard-coded logic. *(Caveat: a brand
new household will have no `plan_blocks` row until Stage 1's onboarding survey ships, so "use the
app" means "safely, with no data leakage" here, not yet "get a personalized plan out of the box.")*

---

## Stage 0.5 — Household Membership Hardening (done, one gap flagged open)

Added mid-build, after Stage 0 was first drafted — shipped alongside the Stage 0 auth/RLS work
rather than deferred, since it closes real gaps in the same trust boundary.

- [x] Traditional email + password sign-in (`signInWithPassword`/`signUp`), made the **default**
      tab ahead of magic link (magic link kept as the second tab — useful for signing in from a
      new device without re-entering a password)
- [x] Join-approval flow: `household_members.status` (`pending`/`approved`). `join_household()`
      lands a requester as `pending`, not immediately able to read/write household data; an
      existing approved member calls `approve_member()`/`reject_member()`. RLS on
      `plan_ticks`/`plan_entries`/`plan_blocks` requires `status = 'approved'`, not just
      membership.
- [ ] **Open gap, flagged not fixed:** anyone who can prove ownership of an email address can
      still create a brand-new household from scratch — `create_household()` has no allow-list.
      Join-approval only helps once a household already exists with someone to approve requests.
      Not scheduled — revisit if this app is ever advertised or shared beyond invited households.

---

## Stage 1 — Onboarding & Personalization Data

The onboarding survey is the single input that the training plan, the exercise library, and
the recipe system all depend on — building it once, covering all three domains, avoids
repeated onboarding passes later.

- [x] Onboarding survey — training side: goals, body data, equipment, allergies (cross-refs
      Stage 2), injuries, time constraints, frequency, space/environment constraints (living
      room, garage gym, full commercial gym, outdoor park — feeds both the Exercise Library,
      Stage 2, and Couples Harmony Workouts, Stage 6). **First-pass question set** (2026-08-03),
      not the final one — see note below.
- [x] Onboarding survey — **food side**:
  - [~] Allergies & intolerances — shared with the training-side allergies field above rather
        than a second copy (comma-separated input, parsed into a `text[]` array — "structured"
        in the sense of being queryable per-item, but not yet a canonical allergen taxonomy/
        dropdown; revisit when Stage 3's real allergy safety-filtering is built)
  - [x] Cuisine preferences (multi-select: Italian, Mexican, Indian, Mediterranean, Asian,
        American, + free text)
  - [x] Who cooks (Chris, Martina, both, alternating) — stored at the household level, not
        per-person
  - [x] Cooking for kids? (household level)
  - [x] Time available to cook (minutes per meal)
  - [x] Fresh-cook vs. prep-ahead preference
- [x] Store onboarding survey results as structured household/person profile data — two new
      tables, `person_profiles` (per household_id + person_key) and `household_profiles` (per
      household_id, for the shared who-cooks/cooking-for-kids answers), `sql/010_onboarding_
      profiles.sql`, same approved-member RLS pattern as the other household-scoped tables.
      Each table has a `raw_answers jsonb` escape hatch so new questions don't need a migration
      until they're worth promoting to a typed column.

> **2026-08-03 implementation note:** built as a first pass, per Chris's steer to focus on
> implementation over an exhaustive final question set. Shown as a gate in the auth-gate script
> (after the health disclaimer, before the app), keyed off `person_profiles.completed_at` so it's
> per-device-independent (checked in Supabase, not localStorage) — "Skip for now" re-prompts next
> browser session rather than never again, since there's no in-app place yet to reopen it; that's
> a natural fit for Stage 6's planned tab restructuring. Every field is optional and the household-
> level fields (who cooks, cooking for kids) get overwritten by whoever submits the form most
> recently — fine for two people who can coordinate, not designed for larger households.
- [ ] **Tension/discomfort areas** question, for Stage 6's joint warm-up/breathing/stretching
      feature: "Where do you tend to carry tension or discomfort?" — multi-select (lower back,
      neck, feet, shoulders, hips, none). Deliberately separate from the injuries/medical field
      above — an injury is a specific event or diagnosis, this is normal everyday tension and
      shouldn't carry the same weight. **Scheduled to ship together with Stage 6, not before** —
      confirmed 2026-08-04: there is no value in adding this field earlier, since nothing reads
      it until the warm-up-matching logic exists, and building the field UI twice (once now,
      once again when Stage 6 needs its own edit surface anyway) is wasted work. Build it as
      part of the Stage 6 profile-editing UI below, not as a standalone add to the initial
      survey.
- [ ] **Edit onboarding answers after initial completion** (added 2026-08-04 — Chris: "this
      will be fundamental if medications/dosage change or new injuries occur"). Right now
      there's no way to change any onboarding answer once submitted — goals, body data,
      equipment, **allergies, injuries**, cuisine preferences, all of it. That's a real gap, not
      just a UX nicety: injuries and allergies feed the hard-exclusion safety logic in Stage
      2/3 (see the safety note at the end of this document) — if a new injury, a resolved one,
      or a medication/dosage change isn't reflected, the Coach keeps filtering against stale
      data, which is the opposite of what that hard-filter guarantee is supposed to protect
      against. **The backend already supports this for free** — `upsertPersonProfile`/
      `upsertHouseholdProfile` are upsert-based (see `sql/010_onboarding_profiles.sql`), so
      resubmitting the onboarding form for a person who's already completed it just updates
      their row; nothing to change there. The only missing piece is an in-app entry point to
      reopen the form after the initial gate has passed — that's the Stage 6 profile-editing UI
      item below, not new backend work.
- [ ] Data export (CSV/JSON) — doubles as the GDPR "right to access/portability" answer.
      *(Moved here from Stage 0 on 2026-08-03 — not a second-household safety blocker the way
      auth/RLS/plan-as-data are, so it doesn't need to gate the foundation stage; matches how
      `Product_Roadmap.md` originally scoped it.)*
- [ ] Account security hardening, expanded scope (2026-08-03): explicit "forgot password" reset
      link, in-app password change, in-app 2FA enable/disable control, and — later — third-party
      sign-in options ("log in with Google", "log in with Strava," etc.). The current
      password + magic-link setup works for now and already gives an implicit recovery path
      (a locked-out password user can still get in via magic link on the same account); this
      item is about making that explicit and adding real 2FA/social-login control, not fixing
      something broken today.

**Exit criterion:** every household has a structured training + food profile before they see
their first exercise or recipe suggestion.

---

## Stage 2 — Exercise Library Core

Exercises as data, for the same reason `plan_blocks` moved the training progression out of
hard-coded branches: right now every exercise's instructions, cues, and safety notes are
written out in full text wherever they're used (see Chris's kettlebell routine in the current
`plan_blocks` seed). A library lets the Coach reference `exercise_id` + a few filter tags
instead of regenerating or re-sending full instructions each time — lower token cost, and a
single place to maintain an exercise instead of copies scattered across plan blocks.

- [x] Exercise data model — `exercises` table, `sql/011_exercises.sql`: name, category (strength
      / cardio / mobility / warmup / breathing / stretching), muscle_groups (array),
      equipment_required (array — matches the Stage 1 equipment answer), space_requirement
      (array), difficulty_level (beginner/intermediate/advanced), instructions,
      contraindication_tags (array, **informational only** — see safety note at the end of this
      document), target_area (array: lower_back / feet / neck / shoulders / hips / general — for
      Stage 6's warm-up matching), parent_exercise_id (nullable, self-referencing — for safer/
      harder variants), visibility (private / household / community), source (system-seeded /
      user / community), created_by. `household_id` is **nullable** (deliberate departure from
      the pattern on `plan_blocks`/`plan_entries`/`person_profiles`, which are always
      household-scoped): `null` means system-seeded/global, visible to every household, not just
      this one — exercises are a shared reference library, not per-household data. Same RLS
      pattern otherwise (approved-member read/write; `household_id is null` rows are read-only
      to everyone via RLS, writable only by migrations).
- [x] **Interchangeability fields** (added 2026-08-04, `sql/012_exercise_interchangeability.sql`,
      corrected same day in `sql/013_fix_movement_family_naming.sql` — see below; per Chris:
      individual exercises within a workout day need to be independently swappable — e.g. a
      barbell sumo deadlift, a dumbbell sumo deadlift, and a kettlebell sumo deadlift should each
      be their own distinct row, but all three interchangeable for the same workout slot):
      - `movement_family` (text, nullable) — a plain grouping tag shared by exercises that do
        the same fundamental movement, **named equipment-agnostically** so a future barbell/
        dumbbell variant can join the same family as the kettlebell one (e.g. `sumo_deadlift`,
        not `kb_sumo_deadlift`). Backfilled on the 12 seed rows: `squat` groups Kettlebell Box
        Goblet Squat with Band Squat; `cardio_interval` groups Treadmill Interval Walk/Run with
        Cardio Intervals (Walk/Bike) — concrete examples of "same movement, different equipment,
        interchangeable." **Kept strictly separate from `parent_exercise_id`**, which stays
        reserved for the safety-driven "easier/harder/safer variant of" meaning (Swing → Sumo
        Deadlift). 013 fixes a same-day mistake in 012, which had incorrectly grouped Swing and
        Sumo Deadlift under one equipment-coupled family (`kb_hip_hinge`) — those are different
        movement patterns (ballistic vs. controlled hip hinge) whose real relationship is
        already `parent_exercise_id`, not an equipment-interchangeability one; each now has its
        own equipment-agnostic family (`swing`, `sumo_deadlift`) instead.
      - `discipline` (text[], default empty) — cross-cutting labels (yoga, pilates, calisthenics,
        physical_therapy, etc.) that don't map onto one `category` value, kept **separate from**
        `category` rather than folded into it (Chris's call, 2026-08-04) — an exercise can be
        `category: 'stretching'` and `discipline: ['yoga']` at the same time. Only backfilled
        where genuinely accurate today (`Front Plank`, `Wall/Knee Push-up` → `['calisthenics']`);
        empty on the rest since kettlebell/band training doesn't cleanly belong to any of the
        listed disciplines. The broader vision — bodyweight, free weights, gym machines,
        calisthenics, yoga, pilates, physical-therapy-style exercises, all as distinct
        combinable/interchangeable records — is a later seeding effort, not scoped yet;
        `equipment_required` already handles bodyweight/free-weights/gym-machines (open-ended
        array, no schema change needed) and `discipline` is now ready for the rest.
- [ ] **Slot-based session structure** (added 2026-08-04, requirement for the deferred
      `plan_blocks`-references-`exercise_id` item below, not built yet): when that refactor
      happens, each workout day must be a list of independent **slots** — one `exercise_id` +
      sets/reps/weight per slot — rather than the current collapsed-text-blob segments (e.g.
      Chris's Monday "Kettlebell" segment is one string covering three exercises at once). Only
      a slot-per-exercise structure lets a future "swap this exercise" feature substitute one
      slot's `exercise_id` (filtered by `movement_family` and the household's available
      equipment) without touching the rest of the day.
- [x] **Exercise contraindications are a safety feature, not a preference filter** — see note
      at the end of this document before building any AI-facing exclusion logic. (Standing
      reminder, not an implementation task — kept as its own line so it isn't missed.)
- [x] Seed the exercise database from the exercises already defined in the live `plan_blocks`
      seed data (Chris's kettlebell circuit, Martina's band/kettlebell/cardio progression) — 12
      exercises, `source: 'system-seeded'`, `household_id: null`. Includes the
      **Kettlebell Swing → Kettlebell Sumo Deadlift** `parent_exercise_id` link — the actual
      substitution already made manually for Chris's back, now real linked data instead of only
      a text description inside `plan_blocks`.
- [ ] **Bulk-seed the broader library** (bodyweight, free weights, gym machines, calisthenics,
      yoga, pilates, physical-therapy-style, etc. — Chris's stated eventual goal). Not started —
      `docs/exercise_library_template.csv` + `docs/exercise_library_template_guide.md` (added
      2026-08-04) are the intake mechanism: a fillable CSV covering every `exercises` column,
      with a guide explaining the `movement_family` (same movement, different equipment) vs.
      `parent_exercise_name` (safety substitution) distinction — the exact thing that needed a
      same-day fix in the first 12 rows. Waiting on Chris to fill it in and hand it back.
- [ ] Exercise browser/detail view — instructions, muscle groups, equipment needed, safer/harder
      variants. **Deliberately deferred (2026-08-04):** this is real app UI, which means editing
      the compiled DC bundle (the extract/splice pipeline, not a plain-script edit like the
      onboarding survey) — worth designing the UX with Chris rather than guessing. Backend is
      ready: `window.SupaClient.fetchExercises()` already exists and returns every readable
      exercise (system-seeded + this household's own, RLS-filtered).
- [ ] `plan_blocks` generation and the Coach reference exercises by `exercise_id` instead of
      embedding full instructions — this is the actual token-reduction payoff. **Deliberately
      deferred (2026-08-04):** a real architectural change to how the training plan is
      structured; premature before there's a browser view or Coach-generation flow to benefit
      from it.

**Exit criterion:** a new 12-week block (manual or Coach-generated) can be built by selecting
exercise IDs rather than writing out instructions from scratch each time.

---

## Stage 3 — Recipe System Core

Recipes as data, before recipes as a browsable feature. Build the model right once, since
Stage 8 (community) and this stage's own variations both extend it rather than replace it.

- [x] Recipe data model — **three tables, not one**, `sql/014_recipes_and_ingredients.sql`,
      mirroring Stage 2's exercise-library design:
      - `recipes` — title, meal_slot (breakfast/lunch/dinner/snack — added beyond the roadmap's
        original field list, since the app's actual hardcoded recipe data is already organized
        this way), cuisine_type, prep_time_minutes, cook_time_minutes, make_ahead_suitable,
        kid_safe, allergen_tags (array), protein_source, instructions, servings,
        calorie_estimate, visibility, source, parent_recipe_id (nullable — for variations),
        created_by. `household_id` **nullable**, same reasoning as `exercises` — `null` means
        system-seeded/global.
      - `ingredients` — a **reusable, searchable catalog**, not a blob embedded per recipe: name,
        category, default_unit (g/ml/count), calories_per_unit, allergen_tags, visibility,
        source, created_by. This is what actually makes a proper multiselect/search ingredient
        picker possible later — see the note below on the current Meals-tab dropdown.
      - `recipe_ingredients` — the join table fulfilling the roadmap's original "ingredients
        (structured, not a blob)" requirement: recipe_id, ingredient_id, quantity (in the
        ingredient's own unit), display_order, notes.
- [x] **Allergy tagging is a safety feature, not a preference filter** — see note at the end
      of this document before building the filtering UI. (Standing reminder, kept as its own
      line so it isn't missed, same as Stage 2's contraindication note.)
- [x] Seed the recipe database (starter set — ported from the app's actual hardcoded `FOOD_INFO`
      (47 ingredients) and `RECIPES` (breakfast recipes) constants, the same "hardcoded, needs to
      become data" situation `plan_blocks` and the exercise library were both in before their own
      migrations). 9 breakfast recipes seeded cleanly. **Dinner recipes deliberately not seeded**
      — the hardcoded dinner "recipes" are mostly flexible templates with built-in alternatives
      ("Chicken or tuna," "Lentils or tofu") or non-ingredient placeholders (`Treat`, `Ate out`),
      so forcing them into fixed ingredient lists would misrepresent them; left for Chris to
      redo properly via the template below instead of a mechanical port.
- [ ] **Bulk-seed the broader recipe library** (Chris's stated goal, same shape as Stage 2's
      exercise intake). Not started — `docs/recipe_library_template.csv` +
      `docs/recipe_ingredients_template.csv` + `docs/recipe_library_template_guide.md` (added
      2026-08-04) are the intake mechanism: two linked CSVs (recipe metadata, and a long/
      relational ingredients-per-recipe list) plus a guide explaining why ingredients need to
      stay a shared, consistently-named catalog rather than free text per recipe. Waiting on
      Chris to fill it in and hand it back.
- [ ] Recipe Browser UI — grid/list view, filter by: allergy-safe, kid-safe, cuisine type,
      prep time, make-ahead suitability. **Deliberately deferred (2026-08-04)**, same reasoning
      as Stage 2's exercise browser: real app UI needs the compiled-bundle edit pipeline, worth
      designing with Chris first. Backend is ready: `window.SupaClient.fetchRecipes()` and
      `fetchIngredients()` already exist.
- [ ] **Ingredient picker: searchable multiselect, not a single-select dropdown** (added
      2026-08-04, per Chris — flagged as cumbersome in the *existing, live* Meals tab, not a
      hypothetical future problem). The current meal-builder (`dinnerRows`/`plateRows` in the
      compiled app source) renders one category-scoped `<select>` per row (Base/Protein/Carb),
      one ingredient at a time, with a manual "add row" step to include more — exactly the
      cumbersome flow described. Whatever UI eventually replaces it (this Recipe Browser, and/or
      a rebuilt Meals tab querying `ingredients` instead of the hardcoded `FOOD_INFO`/`RECIPES`
      constants) **must** offer a type-to-filter search plus multiselect against the
      `ingredients` catalog instead of one dropdown per slot. Not built yet — tracked here so it
      isn't lost before that UI work starts.
- [ ] Recipe detail view (ingredients, instructions, nutrition estimate)
- [ ] Recipe edit / create variations — fork an existing recipe (parent_recipe_id), swap
      protein source or spice mix, save as a new linked recipe

**Exit criterion:** either of you can browse, filter, and open a recipe without needing the
Coach — the database stands alone as a feature.

---

## Stage 4 — Meal Planning Integration

- [ ] Recipe Browser → date picker → push to weekly meal planner
- [ ] Weekly meal planner updates the shopping list automatically
- [ ] Shopping list: smart quantity units (count for eggs, grams for flour), calorie estimate
      per list, save/reuse previous lists
- [ ] **Couple Portion Splitter** (hero feature) — one recipe, two macro-correct portions
      (Chris / Martina), using the household's individual profiles from Stage 1. Alongside
      Stage 6's Couples Harmony Workouts, this is one of two hero features — both exist to make
      the app's core purpose visible: unifying and aligning exercise and nutrition *for a
      couple*, not just tracking one person at a time. **Differentiation check (2026-08-09):**
      Nutrola (general nutrition tracker, 2M+ users) already does reactive per-partner
      portion-splitting from a shared recipe — see `Competitive_Landscape_Addendum.md` §1a.
      This feature's differentiation needs to rest on being *prescriptive* (computed from each
      person's macro targets before cooking) and integrated with the training-plan coaching
      loop, not on the shared-recipe-split concept alone — worth confirming against a firsthand
      trial of Nutrola before this stage's build starts.
- [ ] Pantry Clearer — select 3–4 leftover ingredients, AI generates a macro-accurate recipe
      that respects the household's allergy/cuisine profile, integrates into the weekly plan

**Exit criterion:** a recipe found in the browser can go from "found" to "on the shopping
list, portioned for both of you" without manual recalculation.

---

## Stage 5 — Coach Intelligence & Personalization

- [ ] **Generalized content feedback** — one mechanism, not two: a `content_feedback` table
      (item_type: 'recipe' | 'exercise', item_id, household_id, person_key, rating, reason)
      that both recipes and exercises write to. Keeps "does this household like this, and
      why" in one place instead of drifting into two parallel systems.
- [ ] Coach recipe suggestions filtered by the Stage 1 food profile (hard-exclude allergens,
      soft-prefer cuisine/time/make-ahead preferences)
- [ ] Coach exercise suggestions filtered by the Stage 1 equipment/space profile (hard-exclude
      contraindicated exercises per the person's own injury data, soft-prefer liked
      equipment/space matches)
- [x] **Session timer** (added 2026-08-05, from `Feature_Addendum_2.md` — the actual missing
      source for the two items merged below on 2026-08-04, found and merged same week; see
      [[cadence-handoff-gaps]]-style note in the version history). **Built this first** — it's
      the shared dependency the next two items, Off-Schedule Workout Planner below, and Stage
      6's Couples Harmony Workouts interval harmonization all quietly assume exists.
      **Schema/backend done (2026-08-05)**, `sql/015_session_timer_and_assessments.sql`: one
      `workout_sessions` table, not a separate system per feature — `session_type`
      ('training' | 'off_schedule' | 'couples_harmony' | 'assessment'), `linked_exercise_id` /
      `linked_plan_block_id` / `linked_assessment_definition_id` (all nullable — the last one is
      a refinement over the addendum's literal shape, added because a completed assessment
      needs to record *which* `assessment_definitions` row it tested, and neither of the other
      two FKs can point there), `mode` ('amrap' | 'for_time' | 'straight_sets' | 'timed_hold'),
      `target_duration_seconds`, `target_rounds`, `start_time`/`end_time`,
      `completed_rounds`/`completed_reps`/`distance`/`result_value`. Always household-scoped
      (`household_id not null`, unlike exercises/ingredients/recipes) since sessions are
      personal activity logs, not a shared reference library. `window.SupaClient.
      startWorkoutSession()`/`updateWorkoutSession()`/`fetchWorkoutSessions()` added.
      **Timer widget UI built (2026-08-10)** — a floating "Start workout" trigger (bottom-right,
      visible once signed in with an approved household) opens a Modernist-styled overlay: pick
      a mode (AMRAP / For Time / Straight Sets / Timed Hold), set targets, Start calls
      `startWorkoutSession()`. Running screen is mode-specific — AMRAP shows a countdown clock
      plus a tap-to-increment rep counter, For Time/Timed Hold show a plain count-up stopwatch,
      Straight Sets tracks "Set N of target" with an auto-starting rest countdown (skippable)
      between sets. Finish prompts for/confirms the final result (reps, sets, distance, or
      elapsed time depending on mode) and calls `updateWorkoutSession()` to close the session.
      **Built the same way as the auth-gate/onboarding overlay — a standalone script bolted on
      top of the app, not an edit inside the compiled DC bundle** — see
      `cadence-dc-bundle-editing` memory; no existing DC tab had a natural home for a running
      timer yet, and this sidesteps that whole risk surface entirely. The trigger button is a
      placeholder entry point, not the final intended UX — worth linking from inside the Today
      card (e.g. a "Start session" button per person) once that bundle edit is worth doing.
      Verified via a headless Playwright smoke test (zero console errors, existing auth-gate
      unaffected) and a stubbed-`SupaClient` click-through test exercising the AMRAP and
      Straight Sets flows end to end (a real signed-in test still needs Chris — same limitation
      as the original auth-gate work). **Still not built**: pause/resume (a workout can be
      started/finished but not paused mid-session — acceptable gap for v1, worth adding if it
      turns out to matter in practice), persistence across a page reload (the running timer's
      elapsed time/reps live in memory only — a reload mid-session loses that local state,
      though the started `workout_sessions` row itself is safely in the database), onboarding
      integration for the fitness assessment, repeat-test scheduling, the progress trend view,
      and the post-workout questionnaire prompt — all explicitly next now that this exists.
- [~] **Standard onboarding fitness assessment, with repeat testing** (added 2026-08-05, from
      `Feature_Addendum_2.md`) — a baseline fitness check (AMRAP, to-failure, max weight,
      distance, or timed-set style), repeated at intervals so progress is visible over time
      instead of only inferred from the training log. **Schema/seed done (2026-08-05)**, same
      migration as the session timer: `assessment_definitions` catalog (name, protocol
      description, test_type, unit, equipment_required — `household_id` nullable, same
      system-seeded/global pattern as exercises/ingredients/recipes), seeded with the starter
      set: AMRAP push-ups (60s, unit reps), max plank hold (to-failure, unit seconds), 1km run
      time (timed, unit **seconds** — the fixed part is the distance, the tracked result is
      time, corrected from a first-draft mistake of unit=km before applying), max kettlebell
      deadlift for 5 reps (max_weight, unit kg). A completed assessment is just a
      `workout_sessions` row with `session_type = 'assessment'` — reuses the session timer above
      rather than parallel logging. `window.SupaClient.fetchAssessmentDefinitions()` added.
      **Onboarding integration built (2026-08-10)**: after a successful "Save & continue" on the
      Stage 1 profile survey (not after "Skip for now" — someone skipping the whole survey
      almost certainly doesn't want a test prompt either), a "One more thing — want to log a
      quick baseline fitness test now?" step offers an assessment picker. Picking a definition
      reuses the session timer's running/finish/feedback screens wholesale — an assessment is
      just a `workout_sessions` row with `session_type = 'assessment'` and
      `linked_assessment_definition_id` set, so the timer itself doesn't need to know it's a
      test — mapped by `test_type`: `amrap` → the AMRAP timer (time cap defaults to 60s,
      editable), `to_failure`/`timed` → the open stopwatch modes (no target needed), `max_weight`
      → a direct single-number entry screen with no clock at all (start and finish the session
      in one step). Also reachable any time afterward via a "Take a fitness assessment instead"
      link on the regular Start Workout setup screen, not just during onboarding — a small bonus
      that gives ad hoc repeat-testing today, ahead of Rolling Plan Blocks automating it later.
      Exposed as `window.CadenceWorkoutTimer.openAssessmentPicker()`, a small public hook so the
      onboarding survey (a separate script) can trigger it without reaching into the timer
      widget's closure. **Not built**: repeat-test scheduling (extends Rolling Plan Blocks below,
      at block boundaries — can't be built before that item exists) and the progress trend view
      (alongside Stage 6's progress pictures and the Coach summary dashboard, neither built yet).
- [x] **Post-workout questionnaire** (added 2026-08-05, from `Feature_Addendum_2.md` — this
      replaces the placeholder reconstruction merged 2026-08-04 before this document was found;
      see the version history for what changed). Optional prompt after a session ends: how it
      felt physically/emotionally, reps/sets/distance for objective modes. Depends on the
      session timer above specifically so the objective portion auto-fills from what was
      already tracked live — the person only answers the subjective part. **Schema done
      (2026-08-05)**: `workout_feedback` (session_id FK to `workout_sessions`, **unique** — one
      feedback row per session, a constraint missed in the first pass of this migration and
      added same-day in `sql/016_fix_workout_feedback_uniqueness.sql` once
      `upsertWorkoutFeedback()`'s `onConflict` needed it to actually function — perceived_effort
      1–10 RPE-style, physical_state, emotional_state, notes). `window.SupaClient.
      upsertWorkoutFeedback()` added. **UI built (2026-08-10)**, hanging directly off the timer
      widget's Finish screen as planned — "How did that feel?" shows a 5-face tap-to-select
      effort picker (easy → maximal, per Chris's reference — simple flat SVG faces matching the
      Modernist ink-on-cream style, not colour emoji; mapped onto the existing 1–10
      `perceived_effort` column at 2/4/6/8/10 rather than a schema change), a Physical state row
      and an Emotional state row (both the shared 5-point great/good/okay/low/poor scale), and
      an optional free-text note, then Save or Skip.
      **Genuinely skippable, not just in UX but in the data too**: submitting with nothing
      selected behaves exactly like Skip (no `upsertWorkoutFeedback()` call, no pointless
      all-null row written) rather than technically-optional-but-still-writes-something.
      **`physical_state`/`emotional_state` reuse the
      same scale as Stage 6's existing "How am I feeling" Today-tab input — one mood vocabulary
      used in two contexts (daily check-in, post-workout), not a second one invented** — this is
      the resolution to the overlap flagged when Addendum 4/5 were merged without this document.
      Genuinely optional/skippable — forcing it after every session is exactly what turns into
      an ignored nag screen. Perceived effort (RPE) is worth including even though early drafts
      didn't ask for it explicitly — it's the single most useful number for Rolling Plan Blocks'
      progression logic (hold/increase/back off) and it's one tap, not a burden. Pairs directly
      with the existing `content_feedback` idea below — a session that felt terrible is exactly
      the kind of signal that should influence what the Coach suggests next, the same way a
      disliked recipe does. **Not built** (deliberately out of scope for this pass, tracked as
      its own nested item below): voice/text enrichment on top of this quick-tap default.
  - [ ] **Voice/text enrichment** (from `Feature_Addendum_4.md`) — on top of the fast sliders/
        icons default (done in under 10 seconds), an optional "want to tell your coach more?"
        step lets someone type or speak a free-text note instead of/alongside the sliders —
        captures nuance sliders can't ("lower back was fine warming up, only bothered me on the
        last few reps").
  - [ ] **Transcription: on-device only, never a cloud speech-to-text API** — Apple's Speech
        framework / Android's SpeechRecognizer. Free, and the audio never leaves the device (a
        cloud STT service would be a third-party subprocessor needing privacy-policy/DPA
        disclosure — avoided entirely by staying on-device, which matters given this app's GDPR
        posture, see `Brand_Identity_Marketing.md` §5).
  - [ ] Extraction: a small Claude Haiku call on the resulting text only (never the audio),
        pulling structured signals (pain location, mood shift, a notable quote) into two new
        `workout_feedback` columns beyond the ones above: `raw_note` (text) and `note_source`
        ('voice'|'text'). Token cost is negligible (roughly €0.0009–0.0017 per note, converted
        at the €1 ≈ $1.156 rate used throughout `Cost_Model_Addendum.md`) — not a real
        constraint on how often this gets offered.
  - [ ] Same privacy treatment as the progress-photos note earlier in this document: private by
        default, never entering any community feature, deletable via the Stage 1 data-export/
        deletion work. Be conservative about how much raw note text round-trips into future
        Coach prompts versus staying in the person's own history — the extracted structured
        signals should drive Coach suggestions, not necessarily the raw note itself every time.
- [ ] **Universal voice/text Coach input** (added 2026-08-04, from `Feature_Addendum_5.md`) — a
      shared text-plus-microphone component, usable anywhere the Coach can be asked something
      (recipe suggestions, workout suggestions, general Coach questions, and the post-workout
      note above), rather than each feature building its own bespoke input. First concrete
      application: **recipe suggestions** — alongside the existing dropdown filters (cuisine,
      allergy-safe, kid-safe, prep time), add free text/voice so someone can just say "something
      quick with chicken that isn't spicy." Keep the dropdowns; this is additive, not a
      replacement — structured filters are faster for a narrow, well-defined ask, natural
      language is better for something harder to express as checkboxes. Reuses the post-workout
      note's on-device transcription pipeline above directly — no separate transcription
      infrastructure. **Screen-scoped, not a general chat-anywhere box, at least initially** —
      routing on *where* the input was opened (Recipe Browser vs. workout suggestion vs.
      general) is simpler than full intent classification and gets most of the value; a general
      "ask anywhere" mode is a reasonable later extension, not required to ship this.
  - [ ] **Safety: free text never bypasses hard-exclusion filters.** A recipe request that would
        involve a logged allergen, or an exercise request conflicting with a logged
        contraindication, gets the same hard exclusion it would via structured filters,
        regardless of how the request arrived — enforced in the query-construction layer that
        turns a free-text request into an actual lookup, not left for the model to catch
        case-by-case in conversation. Same non-negotiable-constraint principle as the safety
        note at the end of this document, applied to a new input surface.
  - [ ] Cost profile differs from the post-workout note's tiny extraction calls above — a
        natural-language recipe/workout suggestion is a full generation task (Tier 2/3 routing
        per `AI_Model_Strategy_Addendum.md`, superseding the old binary Haiku/Sonnet "complex
        task" framing in `Brand_Identity_Marketing.md`), not a new cost category. What changes
        is invocation *frequency*: lowering the friction to ask likely increases how often the
        Coach gets used at all — worth watching against the cost model in `Cost_Model_Addendum.md`
        as this rolls out, not assuming it's cost-neutral just because per-call pricing hasn't
        changed. Also now subject to the scope-check layer in
        `AI_Guardrails_Spend_Control_Addendum.md` (free-text Coach input is one of its two named
        surfaces), since this is exactly the kind of free-text entry point that addendum exists to bound.
- [ ] **Off-Schedule Workout Planner** — optional Coach-assisted mode for the existing "add
      activity" feature, for situations with different equipment/space than usual (business
      trip, holiday, hotel gym). An extension of the Coach's suggestion capability, not a
      separate system — depends on the session timer above (ad hoc sessions need timing too),
      the Stage 2 exercise library, and the Coach suggestion logic above, so it can't be built
      before any of those exist.
  - [ ] Ad hoc equipment/space input, reusing the same equipment/space vocabulary as onboarding
        (Stage 1) and the exercise library (Stage 2), entered per-session rather than as a
        standing profile
  - [ ] Coach generates a suggested session by querying the exercise library filtered to the ad
        hoc constraints first, falling back to AI generation only for equipment/space
        combinations not already covered
  - [ ] `situational_workout_templates` table — caches generated sessions by an (equipment,
        space, duration) signature, so the same "hotel gym, 30 min" request doesn't re-trigger
        an AI call for every household that hits it; first request generates and caches, every
        subsequent request from any household reuses it. Same token-reduction logic as the
        exercise library (Stage 2), applied at the session level instead of the
        individual-exercise level.
  - [ ] Logged session integrates with the existing activity log like any other workout
- [ ] Coach adaptive learning — read `content_feedback` history (both recipes and exercises)
      and weight future suggestions accordingly (start simple: "suggested 5 times, accepted
      1" is a usable signal before anything more sophisticated)
- [ ] Rolling plan blocks — once a 12-week `plan_blocks` block finishes, the Coach reviews
      adherence, progression, and exercise-library feedback, then generates the next block
      (referencing exercise IDs, per Stage 2) with progressed loads automatically instead of
      needing a manual rebuild. **Fitness assessment re-testing (above) hooks in here** — a new
      block should automatically prompt a re-test at the boundary, rather than the person having
      to remember on a separate schedule.
- [ ] Monthly survey / plan check-in — Coach reviews logged data and asks targeted questions
      before proposing training plan changes
- [ ] Weekly review note — short auto-generated Sunday summary, written and kept like a
      coach's note rather than just a stats readout
- [ ] Coach monthly/yearly summary dashboard (nutrition + exercise adherence overview). Fitness
      assessment trend display (above) belongs alongside this and Stage 6's progress pictures —
      same kind of "progress over time" content, kept legible at a glance rather than a full
      analytics view.

**Exit criterion:** the Coach's third suggestion — recipe or exercise — for a household is
visibly better targeted than its first, without either of you manually re-explaining preferences.

---

## Stage 6 — Household & Life-Quality Features

Lower-dependency, high day-to-day value — pull any of these forward if they turn out to be
the thing that's actually causing friction in daily use.

- [ ] Global Chris/Martina profile toggle moved to a sticky top header
- [ ] Restructure into one "My Plan" section per person, split into Nutrition and Exercise
      sub-tabs, rather than the current tab layout
- [ ] **Edit onboarding/profile answers UI** (added 2026-08-04) — an in-app screen to review and
      change any Stage 1 onboarding answer after initial completion: goals, body data,
      equipment, allergies, injuries, cuisine preferences, everything. This is the natural home
      for the two Stage 1 items above (reopening the survey at all, and the tension/discomfort
      question specifically — build all three together, not separately). Just a UI: the
      `person_profiles`/`household_profiles` upserts it needs already exist and already work.
- [ ] Dedicated calendar page — week/month/year views, meals + workouts + weigh-ins + plan
      review days together
- [ ] **Joint progress pictures** — both partners' progress photos, trackable together in the
      Coach/Body section, for visual progress over time. Depends only on auth + household model
      + Supabase Storage (already in place) — no dependency on recipes, exercises, or the Coach,
      so it can ship earlier than this stage if convenient.
  - [ ] Client-side compression before upload, capped to a normal mobile screen's native
        resolution (e.g. long edge ~1170–1290px, WebP or high-quality JPEG) — the large original
        never leaves the phone, cutting both storage cost and exposure
  - [ ] **Strip EXIF metadata (especially GPS location) on upload, before the file is persisted**
        — progress photos routinely carry geolocation in EXIF by default; this is a privacy
        requirement, not a nice-to-have (see the privacy note at the end of this document)
  - [ ] Private by default: household-scoped storage, signed URLs, never public — a hard
        boundary no future community feature is allowed to relax (see privacy note)
- [ ] **Milestones & badges** — badges for workouts completed, meals logged, weight lost, muscle
      gained, etc., plus a shareable image/video export of a milestone. Sequenced right after
      progress pictures so the export can include a before/after, though the badge mechanic
      itself only depends on logged history (workouts, weigh-ins, meals), which exists soon
      after auth — not blocked by progress pictures, just better with them.
  - [ ] Milestone/badge data model: a catalog of milestone definitions (criteria_type +
        threshold — e.g. `workouts_completed >= 20`, `weight_lost_kg >= 5`) and a per-person
        achievement log
  - [ ] Trigger logic checks thresholds when relevant data is logged (a workout tick, a
        weigh-in, a meal entry) — event-driven, not a scheduled batch job
  - [ ] Badge display in the Coach/Body section
  - [ ] Shareable export: auto-generated image or short video summarizing a milestone or a
        progress-picture before/after, sized for common social formats (square/story ratios)
- [ ] **Social sharing (web tier)** — download the generated export, or the Web Share API where
      supported. Ships alongside Milestones & badges above, on the current web app — the
      native-posting tier (Instagram Stories, TikTok, etc.) needs real share-sheet integration
      and is scoped in Stage 7 instead, since it isn't achievable well from a web page.
- [ ] Exercise type logging — run, bike, swim, etc., with distance, duration, indoor/outdoor,
      temperature, and a calorie-burn estimate per entry
- [ ] "How am I feeling" input (emotional + physical state) on the Today tab, feeding Coach
      context. **Resolved 2026-08-05** (`Feature_Addendum_2.md` recovered — see Stage 5): this
      is a distinct, general daily check-in, not the same feature as Stage 5's post-workout
      questionnaire — but the two intentionally **share one mood/physical-state vocabulary**,
      used in two different contexts (daily check-in here, post-workout there), rather than
      each inventing its own scale.
- [ ] Gym equipment inventory — structured collapsible list instead of a free-text box (feeds
      the Stage 2 exercise-matching logic directly)
- [ ] Medical section — qualitative only (active injuries, doctor-prescribed constraints,
      allergies); explicitly **not** lab result upload/OCR (cut permanently, see
      `Brand_Identity_Marketing.md` §6 — App Store Guideline 1.4.1 risk)
- [ ] Life Pause / Holiday Mode — pause the plan, auto-recalculate on return
- [ ] Mobile-responsive design — either detect device and adapt automatically, or a manual
      toggle, so the web app is usable on a phone browser ahead of the native port (Stage 7)
- [ ] Full i18n — replace the DOM-pass translation dictionary with a proper keyed `t()` system
- [ ] **Couples Harmony Workouts** (hero feature, alongside Stage 4's Couple Portion Splitter) —
      a weekly shared session that aligns both partners' workouts into one synchronized flow:
  - [ ] Space-aware routing using the Stage 1 space/environment answer (living room, garage
        gym, full gym, outdoor park)
  - [ ] Equipment station-swapping — queries the Stage 2 exercise library for what fits the
        available equipment; if gear is limited (e.g. one kettlebell), alternates station
        intervals so both partners train at once without fighting over equipment
  - [ ] Interval harmonization — shared timed work/rest blocks regardless of each partner's
        weight/intensity. **Powered by Stage 5's session timer** (added 2026-08-05) — this is
        that same timer shared between two people's screens, not separate infrastructure.
  - [ ] **Per-partner exercise variants within the same session** (added 2026-08-04, from
        `couples_fitness_wellness_app_landscape.md` §8.1 — "shared but personalised training"
        is flagged there as the single biggest unresolved gap across every competitor reviewed:
        no app lets two people do the same interval/session structure while each does a
        variant matched to their own level — e.g. one partner does the full exercise, the other
        an easier/harder variant, same timing, separately recorded). Already has the
        infrastructure it needs: Stage 2's `parent_exercise_id` field (safer/harder variants) —
        this is the same substitution already made manually for Chris's back (sumo deadlift
        instead of swing), generalized so Harmony Workouts can pick the right variant per
        partner automatically instead of that being a one-off manual edit.
  - [ ] **Joint warm-up, breathing & stretching** (generalized 2026-08-04 from the original
        "bookend recovery" concept, per `Competitive_Landscape_Addendum.md`/
        `Feature_Addendum_3.md`) — available on *any* couples session, not only the weekly
        Harmony Workout: an optional 5-minute warm-up, a short anti-stress breathing exercise,
        and a stretching session, both partners together, targeted at each person's actual
        reported tension areas (Stage 1's new tension/discomfort question above) rather than
        generic content. One-tap "add 5 minutes" or "skip to workout," fully skippable either
        way, no follow-up questions attached to the choice. **Explicitly not** a mindfulness
        program, meditation library, or anything that scores/comments on presence or
        mindfulness — purely functional (loosen up, breathe, stretch, done). No new table:
        reuses the Stage 2 exercise library with its new `warmup`/`breathing`/`stretching`
        categories and `target_area` tag, and the session timer already scoped above. See the
        brand-voice note in `Brand_Identity_Marketing.md` before writing any copy for this —
        this is exactly the kind of feature that tends to drift into the wrong tone.

---

## Stage 7 — Native App & Store Readiness

- [ ] React Native (Expo) port of the validated web feature set
- [ ] Apple HealthKit integration (read activity data)
- [ ] Strava OAuth integration
- [ ] RevenueCat subscriptions (free tier + one all-inclusive paid tier — no feature gating
      within the paid tier; free-tier scope is an open item pending beta feedback, see
      `Monetization_Model_Addendum.md`)
- [ ] Native push notifications (mood check-in, dinner prep reminder, evening coach nudge)
- [ ] FaceID / TouchID (`expo-local-authentication`)
- [ ] Photo food logging (calorie estimate from a photo)
- [ ] Google/Apple Calendar sync for reminders
- [ ] Native social sharing (Instagram Stories, TikTok, etc.) via `expo-sharing` / native
      share-sheet integration — the native-posting tier of Stage 6's Social sharing feature;
      not achievable well from a web page, so it waits for this stage

**Exit criterion:** ready to submit to app stores.

---

## Stage 8 — Growth & Community

Recipes and exercises are treated as one community system here, not two — same rating
mechanism, same moderation tooling, same visibility model, per the generalized
`content_feedback` approach from Stage 5.

- [ ] **Community library** — publicly browsable, growing database of both recipes and
      exercises, separate from each household's private content
- [ ] Ratings (1–5 or thumbs) on both recipes and exercises, sort by newest / most popular
- [ ] Community moderation/reporting — needed before this is public: a growing
      user-submitted library needs a way to flag incorrect allergen tags, incorrect
      contraindication tags, or inappropriate content
- [ ] Visibility controls — publish a household recipe or exercise to the community, or keep it private
- [ ] Community content feeds the AI's sourcing for both recipes and exercises (larger, more
      varied suggestion pool, lower generation cost since more content already exists as data)
- [ ] Barcode/ingredient label image recognition
- [ ] Photo-upload recipe creation (photo → estimated recipe + calories)

**Note:** this stage is placed after native launch deliberately — a community feature needs
real users to have any value, and needs moderation tooling that isn't worth building for a
two-person household. Revisit sequencing once Stage 7 ships and usage data exists.

---

## Unscheduled / needs clarification

- **Maps** (from Notes 1) — purpose unclear (exercise route tracking? recipe restaurant
  discovery?). Not scheduled until the use case is defined.
- **Multi-model AI routing** (Gemini/OpenAI alongside Claude) — deliberately deprioritized,
  see `Product_Roadmap.md` §3 and `Brand_Identity_Marketing.md`. Revisit post-PMF if API
  cost at scale justifies the added engineering/safety-policy surface. *(2026-08-09 resolved:
  `AI_Model_Strategy_Addendum.md`'s provider-agnostic abstraction layer is not jumping the
  queue — per Chris, it slots in wherever the dev roadmap naturally reaches it, no special
  sequencing. Note it now also carries a second rationale beyond cost — provider-outage
  resilience for the tiered task-routing model — see that addendum's "Core philosophy".)*
- **Specialized/fine-tuned coaching agent** — running a purpose-built agent for the Coach
  role instead of a general-purpose model with a system prompt. Speculative architecture
  idea, not a concrete feature yet — revisit once usage volume and the adaptive-learning
  data from Stage 5 make it clear what "specialized" would actually need to mean.

---

## Safety note: allergy and contraindication tagging

Both allergies (food) and contraindications (exercise) belong in a different category from
taste/preference — an incorrect "allergy-safe" or "safe for back injuries" label is a genuine
harm vector, not a bad recommendation. When Stage 2/3's tagging and Stage 5's Coach filtering
are built:

- Allergen and contraindication exclusion should be a **hard filter** (never shown, never
  suggested), sourced from the person's own onboarding/injury data — not a ranking signal the
  way cuisine or exercise-type preference is.
- Community-submitted recipes and exercises (Stage 8) need their allergen/contraindication
  tags treated as user-asserted-but-unverified — worth a visible "tagged by contributor,
  verify for yourself" disclaimer once content isn't all coming from your own household. A
  crowd-sourced "this is safe for bad backs" tag is not a medical claim the app should treat
  as authoritative.
- The Coach's system prompt should be explicit that allergen and contraindication exclusions
  are non-negotiable constraints, not preferences to weigh against variety.
- **The hard-filter guarantee is only as good as the underlying data's freshness.** A new
  injury, a resolved one, a new allergy, or a medication/dosage change that isn't reflected in
  `person_profiles` means the Coach keeps filtering against stale data — silently wrong in
  either direction (missing a new real constraint, or needlessly excluding something no longer
  relevant). This is why Stage 6's onboarding/profile edit UI (see Stage 1 and Stage 6) isn't
  optional polish — without it, the hard-filter promise above degrades the moment anyone's
  situation changes after their first survey.

---

## Privacy note: progress photos and shareable exports

Same principle as the safety note above — hard-excluded/protected data categories vs. soft
preferences — applied to a different domain. Progress photos and their downstream shareable
exports (Stage 6) carry more privacy weight than most other content in the app:

- Private by default, household-scoped, **never** entering any community/public surface the
  app builds later (Stage 8) — a hard boundary, not a default a future visibility toggle could
  relax.
- EXIF metadata (especially GPS location) stripped on upload, before the file is persisted.
- Shareable exports should require the person to explicitly confirm exactly what's included in
  each specific post — which photo, whether exact weight numbers are shown — rather than ever
  auto-generating and posting on someone's behalf. The person decides per-share, every time.

---

## Design constraint: no stakes, wagers, or bets

Added 2026-08-04, from competitive research (`Competitive_Landscape_Addendum.md`) and
`Feature_Addendum_3.md`. Same category as the two notes above — a hard rule, not a default that
could be revisited feature-by-feature:

> **No stakes, wagers, or penalty mechanics, anywhere in the app, under any framing.** Some
> competitor apps in this category use missed-goal penalties or partner wagers as their core
> engagement loop, and it appears to work for at least one of them (Sweatmates — "owe your
> partner dinner if you miss your goal," apparently central to its organic TikTok virality).
> It's deliberately excluded here — not deprioritized, not "off by default," excluded.
> Motivation design in this app stays cooperative and reward-based only: positive reinforcement,
> shared goals, no mechanic where one partner owes the other something for falling short.

This corrects an earlier, weaker framing in `Competitive_Landscape_Addendum.md` §4
("stakes/wager mechanic, if ever added, strictly opt-in") — that framing is superseded and
shouldn't be carried forward; the addendum itself has been updated to match.
