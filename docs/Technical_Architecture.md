# Technical Architecture — Current State, Target State, Migration Plan

> **2026-08-02 status note (read this first):** the sections below were written during
> planning, before Phase 0 auth/RLS/plan-as-data work happened. What's actually true now:
> - Auth (magic-link + password), household RLS, and join-approval are live — see
>   `sql/001`–`007` for the exact applied migrations (not just `001`/`002` as implied below).
> - `src/supabase-client.js`'s API (`fetchTicks`/`upsertTick`/`fetchEntries`/`upsertEntries`/
>   `fetchPlanBlocks`) is live, but **inlined into `index.html`'s auth-gate `<script>` as
>   `window.SupaClient`** rather than shipped as a separate script file — this compiled HTML
>   bundle has no module loader, so a separate `<script src="supabase-client.js">` include
>   (as §5 below suggests) isn't how it actually got wired in. The DC component calls
>   `window.SupaClient.fetchTicks(householdId)` etc. directly.
> - `src/plan-engine.js` is live and verified (`test/test-plan-engine.js`, 392/392 match on
>   `dayInfo`/`segsFor`). As of 2026-08-03 the calendar month range, phase-overview cards, and
>   goal-pacing math are block-driven too (`monthsForBlock()`, `phaseCards()` with its Warm-up
>   bug fixed) — see `Product_Roadmap.md` §3 for the one deliberately-still-global exception
>   (the Today tab's shared week/phase banner).
> - The auth-gate script is a separate, additive `<script>` block in the real `<head>`/`<body>`
>   of `index.html` — it does not touch the compiled DC `<script type="__bundler/...">`
>   payload. See the memory note on DC bundle editing for how that compiled payload is
>   structured and how to safely edit the app logic inside it.

---

## 1. Current state (accurate as of the uploaded build)

- **Delivery:** single self-contained HTML file, compiled from a Design Component
  (`Fitness Plan.dc.html`) to `Training Plan.html`, renamed `index.html`, served free and
  static from GitHub Pages.
- **State:** in-memory React-like component (`Component extends DCLogic`), mirrored to
  `localStorage`, synced to Supabase via 5-second polling (not Realtime).
- **Backend:** two Supabase Postgres tables (`plan_ticks`, `plan_entries`), both **anon-writable
  with no auth** — every policy is `using (true)`.
- **AI:** one Supabase Edge Function (`smooth-handler`) proxies to the Anthropic API, holding
  `ANTHROPIC_API_KEY` as a secret so the client never sees it. Three call sites: coach Q&A,
  recipe suggestion, calorie estimation/spelling correction.
- **Plan logic:** `dayInfo()` and `segsFor()` are literal JS branches keyed on person, weekday,
  and a hard-coded `START`/`LAST` date window (3 Aug – 23 Oct 2026). This is the single
  biggest structural limitation called out in the project overview, and it's correct — it
  means the plan cannot be reused by another household without a code change.
- **i18n:** a dictionary + regex-rule DOM text-pass (`translateDom()`), not a proper `t()` key
  system. Works, but anything not in the dictionary silently stays English.

This is a genuinely well-built single-file prototype. The architecture choices (composed
string primary keys, calories snapshotted at log time, 7-day rolling average, anon key in
client) are documented with reasoning in the project overview and are sound *for a
single-household tool*. The gap is entirely about what changes when a second household
appears.

---

## 2. Target architecture (post-Phase 2)

```
                    ┌───────────────────────────────┐
  iOS / Android ────┤  React Native (Expo) app      │
  (App Store)       │  • NativeWind/Tailwind        │
                     │  • Supabase JS client         │
                     └──────────────┬─────────────────┘
                                    │ REST + Realtime (JWT, per-user)
                     ┌──────────────┼─────────────────┐
                     │  Supabase                      │
                     │  • Auth (email / magic link)   │
                     │  • Postgres + RLS by household │
                     │  • Edge Functions               ├── Anthropic API (Coach)
                     │  • Storage (export files)       ├── Apple HealthKit / Strava (client-side OAuth)
                     └──────────────────────────────────┘
                                    │
                     RevenueCat (subscriptions) ────── App Store / Play Store billing
```

Key changes from current state:

- **Auth replaces the anon key model.** Every table gains `household_id`; RLS policies check
  `auth.uid()` against `household_members`, not `using (true)`.
- **Plan logic moves from code to data.** `plan_blocks` (schema below) replaces `dayInfo()`/
  `segsFor()`. The Coach can propose a change; the app applies it by writing a new
  `plan_blocks` row instead of requiring a code edit.
- **Realtime replaces polling**, now that the audience is >1 concurrent household and correctness
  under concurrent writers matters more.
- **Native wrapper (Expo)** replaces the static HTML file, enabling HealthKit, push
  notifications, and biometric auth — none of which are available to a page in Safari.

---

## 3. Plan-as-data: the `plan_blocks` schema

This directly implements Product Roadmap item 0.3 — the top engineering priority after auth.

### Design

A **block** is one person's N-week program. A block is made of **phases** (weight/effort
tiers) and **week-day rules** (what happens on which weekday within a phase). This mirrors
what `dayInfo()`/`segsFor()` already encode as branches — the schema just externalizes it.

```sql
create table if not exists plan_blocks (
  id           uuid primary key default gen_random_uuid(),
  household_id uuid not null,               -- FK once households table exists
  person       text not null,               -- 'chris' | 'martina' | any future member key
  start_date   date not null,
  end_date     date not null,
  phases       jsonb not null,              -- see shape below
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);
```

`phases` shape (JSON):

```json
[
  {
    "phase": 1,
    "label": "Baseline",
    "weeks": [1, 4],
    "weekday_rules": {
      "mon": { "type": "train", "title": "KB 12kg · 3×10–12", "sub": "Intervals 4.5/6/8 km/h",
               "segments": [{"k": "Warm-up", "v": "5 min treadmill walk at 4.5 km/h"}, ...] },
      "sat": { "type": "light", "title": "Easy walk", "sub": "20–30 min, no kettlebell" },
      "sun": { "type": "rest",  "title": "Rest day", "sub": "" }
    }
  },
  { "phase": 2, "label": "Build", "weeks": [5, 8], "weekday_rules": { ... } },
  { "phase": 3, "label": "Push",  "weeks": [9, 12], "weekday_rules": { ... } }
]
```

### Why this shape

- **Weekday rules, not per-date rules.** The current logic is already weekday-pattern-based
  (Mon–Fri train, Sat light, Sun rest for Chris) — the schema matches that pattern instead
  of forcing 84 individual date rows per person.
- **Phases carry their own week range**, so a block can have 3 phases over 12 weeks or 4
  phases over 16 weeks without a schema change.
- **One row per block**, not one row per day — matches the existing `plan_entries` philosophy
  of "derived, not stored": the app still computes which phase/day applies at render time,
  it just reads the *rules* from the database instead of from `if` branches.

### Migration path

1. Create `plan_blocks` (done: `sql/001_plan_blocks.sql`).
2. Seed it with **exactly the current hard-coded plan** — done, same migration.
3. Replace `dayInfo()` and `segsFor()` internals with `planEngine.dayInfo()` /
   `planEngine.segsFor()` — done (2026-08-02), verified byte-identical against the original
   hard-coded functions via `test/test-plan-engine.js` (392/392 match across a full sweep of
   both people's dates).
4. Generalize the rest of the DC source (calendar month range via `monthsForBlock()`,
   phase-overview cards via `phaseCards()`, goal-pacing math in `statusFor()`/`countProgress()`)
   to read each person's own block dates instead of the global `START`/`LAST` constants —
   done (2026-08-03). See `Product_Roadmap.md` §3 for the one remaining deliberate exception.
5. Build the onboarding survey that generates a new `plan_blocks` row for a new household, and
   the Coach action that proposes phase changes as a new row — not started.

---

## 4. Household + auth model (Phase 0.1–0.2) — done

Implemented across `sql/001`–`007`, applied directly against the live project (not from a
single upfront file — the migration history in `sql/` was reconstructed from Supabase's own
`schema_migrations` table after the fact, so it matches what's actually live). Covers:
`households`, `household_members` (with a `status` column for join-approval),
`create_household()`/`join_household()`/`approve_member()`/`reject_member()` RPCs, and
household-scoped RLS on `plan_ticks`/`plan_entries`/`plan_blocks` requiring
`status = 'approved'`.

---

## 5. Migration-ready web strategy (build once, port once)

Rather than choosing between "polish the web prototype" and "start the RN port," the two
target-stack items that are backend infrastructure rather than UI — **Auth** and **data
access** — were built once, now, in a form Expo can consume unchanged later:

- **`supabase-js` instead of raw `fetch()` calls.** Done (2026-08-02) — the DC component's
  `pull()`/`push()`/`pullEntries()`/`saveEntries()`/`removeEntry()`/`askClaude()` all call
  through `window.SupaClient`'s SDK-backed methods now, not hand-rolled REST calls. The same
  `window.SupaClient` object (currently a plain object attached to `window` from the auth-gate
  script) is the thing that becomes an actual npm module (`supabase-client.js`, already
  drafted with this exact API) on the Expo side — `createClient()`, `.auth.signInWithOtp()`,
  `.from(table).select()/.upsert()`, `.functions.invoke()` are all identical on both sides.
- **Auth and households are backend-only concerns.** Supabase Auth and the
  `households`/`household_members` schema don't care whether the client is a browser tab or
  a React Native app.
- **What stays web-only (correctly):** the DC bundler template itself, the current CSS-in-JS
  styling, and the polling loop (Realtime is an optional upgrade, not required). None of this
  ports to RN — it gets rewritten in Phase 2, which is expected and fine.

## 6. Known limitations carried forward (from the project overview, still accurate)

- Last-write-wins, no conflict resolution — acceptable at household scale, revisit if
  `plan_entries` ever holds shared-edit fields.
- Calorie estimates are estimates (±15% claimed accuracy for presets, unverified for
  Claude-estimated new foods) — worth a visible "estimated" label in the UI if not already
  present.
- No realtime yet — fine until concurrent multi-household usage makes 5-second polling
  visibly laggy.
