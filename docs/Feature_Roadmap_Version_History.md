# Feature Roadmap — Version History

Changelog for `Feature_Roadmap.md`. Bump the version at the top of that file whenever this
history gets a new entry.

---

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
