# Feature Roadmap — Version History

Changelog for `Feature_Roadmap.md`. Bump the version at the top of that file whenever this
history gets a new entry.

---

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
