# Product Roadmap — Chris & Martina Training Plan — Household AI Coach

**Status:** Working prototype in daily use. This document consolidates the five brainstorm
files, the project overview, and reprioritizes based on what actually blocks a public release.

---

## 1. Vision

A household health app for two people who share a life, not just a household: shared meal
planning with individual portions, contextual AI coaching that accounts for mood/equipment/
constraints, and low-friction daily adherence — not another calorie-counting app aimed at
individuals.

**Not building:** GPS/activity tracking (Apple Health/Strava do this better), medical
diagnosis or lab-result interpretation (regulatory and liability risk, cut deliberately),
a general-purpose fitness app for singles.

---

## 2. Guiding principle for sequencing

Sequence by **what blocks a second household from using this safely**, not by what's most
fun to build. Concretely:

1. A second household literally cannot use the app until there's auth + per-household data
   isolation. This is the actual MVP gate — everything else is a nice-to-have until this
   exists.
2. The plan being hard-coded blocks the *product* from being reusable (every new household
   needs a code change), but doesn't block a *demo*.
3. Native app, subscriptions, and health-data-in-app-store concerns only matter once (1) and
   (2) are solid enough to show someone outside the household.

---

## 3. Phase 0 — Foundation (must-have before any second household, even a friendly beta)

| # | Item | Why it's P0 | Status |
|---|---|---|---|
| 0.1 | **Auth** — Supabase Auth, email/magic-link, one account per person, grouped into a household | Currently anyone with the URL can read/write anyone's health data | Done |
| 0.2 | **RLS rewrite** — scope `plan_ticks` / `plan_entries` to `household_id`, drop the anon-write-everything policies | Direct consequence of 0.1; the permissive policies were a reasonable choice for a private single-household tool and are not reasonable beyond it | Done |
| 0.3 | **Plan-as-data** — move the hard-coded 12-week progression (`dayInfo`, `segsFor`) into a `plan_blocks` table | Without this, every new household needs a developer; see `Technical_Architecture.md` §3 and `src/plan-engine.js` | Done |
| 0.4 | **Legal minimum** — Privacy Policy, Terms of Service, in-app health disclaimer, confirm zero-data-retention on the Anthropic API plan in use | Required before any person outside your own household sees the app, beta or not | Drafted |

**0.3 status (2026-08-03):** fully block-driven now, not just `dayInfo()`/`segsFor()`.
`buildMonth()`'s calendar month range, the isPlan tab's phase-overview cards
(`vals.phaseCards`, now `planEngine.phaseCards(block)` instead of hard-coded arrays), and the
weight-goal pacing math in `statusFor()`/`countProgress()` all now derive from each person's
own `plan_blocks` row (`start_date`/`end_date`/`phases`) instead of the global `START`/`LAST`
constants. The `phaseCards()` Warm-up-row bug is fixed (filtered out, matching the old
hand-written convention). One cosmetic side effect: the phase-overview cards now show fuller
wording (reusing the Today tab's `segsFor()` text) instead of a separately hand-trimmed
paraphrase, and the Saturday row reflects one specific week's rule rather than a hand-blended
summary across the whole phase — expected, since there's now one source of truth instead of
two hand-maintained copies that could drift. The Today tab's single shared "Week N of 12 ·
Phase X" banner and the Coach's `planSummary()` text still use the global `START`/`LAST`
constants deliberately (both people's blocks share identical dates today, and picking one
person's block as the "reference" for a shared, single banner wasn't part of this item's
literal scope) — revisit only if that banner needs to be correct for a household where the two
members' blocks have different date ranges.

**0.4 status (2026-08-03):** drafted, not published. `docs/legal/privacy-policy.md` and
`docs/legal/terms-of-service.md` are first-pass drafts with bracketed placeholders
(`{{OPERATOR_NAME}}`, `{{CONTACT_EMAIL}}`, `{{JURISDICTION}}`, `{{DATE}}`) that need your input
before they're accurate or publishable — they are not linked from the app yet. The in-app health
disclaimer **is** wired in: a one-time "Before you start" gate shown after sign-in/household
approval, right before the app renders (guarded by a `localStorage` flag,
`cadence_disclaimer_ack_v1`, so it's shown once per browser, not every session). On the
Anthropic data-retention question: under Anthropic's standard commercial API terms, API
inputs/outputs are not used to train models by default and are retained up to 30 days for
abuse-monitoring unless the account has a Zero Data Retention (ZDR) agreement — this app's Coach
feature calls the API directly (not the consumer Claude.ai product), so that default applies.
Whether this specific account has (or should request) a ZDR agreement is an account-level
setting only Anthropic can confirm — not something verifiable from the codebase — so the privacy
policy draft flags it as a placeholder rather than asserting a status.

**Exit criterion:** a second household can sign up, get a generated (even if generic) 12-week
block, and use the app without seeing the first household's data.

---

## 4. Phase 0.5 — Household membership hardening (added 2026-08-02, done)

Not originally in this roadmap, but shipped alongside 0.1-0.3 once the auth gate was live:

- Traditional email+password sign-in (`signInWithPassword`/`signUp`) alongside magic link.
- Join-approval flow: `household_members.status` (`pending`/`approved`); `join_household()`
  now lands a requester as `pending`, not immediately able to read/write household data; an
  existing approved member calls `approve_member()`/`reject_member()`. Household-scoped RLS
  on `plan_ticks`/`plan_entries`/`plan_blocks` now requires `status = 'approved'`, not just
  household membership.
- **Still open, flagged not fixed:** anyone who can prove ownership of an email address can
  still create a brand-new household from scratch (`create_household()` has no allow-list).
  Join-approval only helps once a household already exists with someone to approve requests.
  Decide later whether an email allow-list is worth adding, or whether this residual gap is
  acceptable given the app isn't advertised anywhere.

---

## 5. Phase 1 — Validate with real households (private beta, still the web prototype)

| # | Item | Notes |
|---|---|---|
| 1.1 | Onboarding survey (goals, body data, equipment, allergies, injuries, time constraints) | Feeds `plan_blocks` generation instead of a developer hand-writing it |
| 1.2 | Couple Portion Splitter | One of two hero features (see `Feature_Roadmap.md` Stage 4) — one recipe, two macro-correct portions. The other hero feature, Couples Harmony Workouts, is scoped in Stage 6 |
| 1.3 | Rolling blocks | Finished 12-week block seeds the next one with progressed loads, via the Coach |
| 1.4 | Data export (CSV/JSON) | Also your GDPR "right to access/portability" answer |
| 1.5 | Global profile toggle, dedicated calendar page (week/month/year, all events) | UI polish items from Notes 1/2 — pull forward if beta users hit friction here |

**Exit criterion:** 5–10 real households complete at least one 12-week block without needing
you to manually edit their plan.

---

## 6. Phase 2 — Native app & store readiness

| # | Item | Notes |
|---|---|---|
| 2.1 | React Native (Expo) port | Only start once Phase 0/1 are stable — don't port a moving target. `src/plan-engine.js` and the `window.SupaClient` data-access API (`fetchTicks`/`upsertTick`/`fetchEntries`/`upsertEntries`/`fetchPlanBlocks`/`callCoach`) were built specifically to port unchanged — see `Technical_Architecture.md` §5 |
| 2.2 | Apple HealthKit + Strava OAuth | Replaces any custom activity tracking — deliberately not building GPS |
| 2.3 | RevenueCat subscriptions | Free tier + single paid tier (couples bundle discount, no premium/power-user tier) — see `Monetization_Model_Addendum.md`, which supersedes the old Notes 4/5 financials. Cost side (Supabase/Vercel/EAS/RevenueCat fee thresholds) now detailed in `Cost_Model_Addendum.md` |
| 2.4 | Push notifications (native) | Morning check-in, dinner prep reminder, evening coach nudge |
| 2.5 | FaceID/TouchID (`expo-local-authentication`) | Low effort, meaningful trust signal for health data |
| 2.6 | Photo food logging | Proxy already exists (Coach edge function) — vision input is a small increment |

---

## 7. Phase 3 — Growth & retention features

Pull from Notes 1/2/3/5, roughly in order of expected impact per engineering hour:

1. Recipe browser + date picker — weekly planner
2. Pantry Clearer (leftover-ingredient recipe generator)
3. "How am I feeling" mood/energy input feeding the Coach
4. Couples Harmony Workouts (Notes 3 — synchronized shared sessions)
5. Life Pause / Holiday Mode
6. Monthly/yearly Coach summary dashboard
7. Weekly review note (Sunday summary, auto-generated, kept like a coach note)
8. Full i18n (replace the DOM-pass dictionary with keyed strings — needed once a
   non-Italian second language is likely)
9. Community recipes
10. Multi-model routing (Gemini/OpenAI) — **explicitly deprioritized**, see feedback

> **2026-08-09 resolved:** `AI_Model_Strategy_Addendum.md`'s provider-agnostic abstraction
> layer (the interface, not multi-provider routing itself) is **not** being pulled forward
> ahead of this item — per Chris, it gets built at whatever point the dev roadmap naturally
> reaches it, same sequencing discipline as everything else here. No special-casing.

**Cut, not deferred** (per Notes 2's own risk assessment, which is correct):
- Medical lab upload/OCR (cholesterol, blood pressure) — App Store Guideline 1.4.1 risk
- Custom GPS/map tracking — Apple Health/Strava already do this

---

## 8. MVP scope for "first public release" (App Store / Play Store)

The smallest version worth shipping publicly:

- Auth + household isolation (0.1–0.2) — done
- Data-driven plan generation from onboarding survey (0.3, 1.1) — 0.3 partially done, see §3 note
- Today / Plan / Body / Goals / Coach / Meals / Shopping tabs — the current feature set,
  minus anything on the cut list
- Legal minimum (0.4)
- Native wrapper via Expo (2.1) with Apple Health read access (2.2)
- Subscription paywall (2.3) — free tier (scope TBD, see note) vs. **one paid tier that
  includes everything** — Coach, multi-household, all features. No feature gating above the
  single paid tier.

> **2026-08-09 resolved:** per Chris, there is exactly one paid tier and it is all-inclusive —
> "Pro tier for the Coach and multi-household features" above is stale language implying a
> second, higher tier, and has been corrected. The free tier's exact scope/cap (was: "e.g. one
> active plan") is deliberately **left open** — Chris wants real beta feedback on where the
> free/paid line should sit before locking a mechanism in. Revisit once beta usage data exists;
> track in `Monetization_Model_Addendum.md`'s open questions, not as a decision to make now.

Everything in Phase 3 ships post-launch based on real usage data, not before.
