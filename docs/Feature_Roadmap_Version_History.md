# Feature Roadmap — Version History

Changelog for `Feature_Roadmap.md`. Bump the version at the top of that file whenever this
history gets a new entry.

---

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
