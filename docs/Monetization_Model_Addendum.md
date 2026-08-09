# Monetization Model Addendum

**Status:** New — supersedes/updates the revenue-projection section of `Brand_Identity_Marketing.md`.
Mergeable addendum; does not touch Feature_Roadmap.md.

## Core philosophy

Optimize for volume and habit formation over high margin per user. The bet: this app's daily-use
hook (meal/recipe generation, morning "what am I eating" clarity) only pays off if the subscription
is frictionless enough that people don't feel they have to justify it monthly. No stakes/wagers
(per permanent rule, Feature_Addendum_3) — the frictionless philosophy applies to pricing too, not
just gamification.

## Subscription structure

- **Free tier:** acquisition funnel only. Exact scope/cap is **explicitly left open**
  (2026-08-09, per Chris) — capped tightly enough that daily habitual use naturally needs the
  paid tier, never nags or upsells within it, but the specific mechanism (feature cap? usage
  cap? time cap?) needs real beta feedback before it's decided, not a launch-day guess. Revisit
  once beta usage data exists.
- **Single paid tier, all-inclusive:** ~€4–7/month per person, or a couples bundle at a
  discount (this is the differentiator competitors without the couples angle can't easily copy
  — see `Competitive_Landscape_Addendum.md`, no direct competitor pairs individualized dual
  coaching with a shared daily habit, though §1a there flags Nutrola as a closer partial match
  than previously documented). **The single paid tier includes everything — the Coach,
  multi-household, every feature in the app. No feature gating behind any additional tier,
  ever** (2026-08-09, per Chris — confirmed, not to re-litigate). No premium/power-user tier —
  explicitly rejected after review; the barrier to entry of an upsell tier was judged not worth
  it for this audience (busy couples/parents).
- Cost structure is favorable: marginal cost per user (server, backend fees) scales roughly with
  revenue per user rather than being a fixed overhead burden.

## Beta structure

- **Closed beta, 12 weeks** (matches the standard 3-month coach plan length — needed to see real
  habit formation and results, not just the novelty-phase honeymoon of a shorter beta).
- Fully free. **Zero affiliate/monetization during beta** — beta is proof-of-concept only, kept
  clean of revenue signals so friction data isn't muddied by "is this recommendation genuine"
  concerns.
- Target: ~15–30 couples, recruited for variety (busy parents, busy professionals, 1–2
  fitness-obsessed as contrast group).
- Primary signal to track: % of days each couple both logged something (not downloads or one-off
  usage). Instrument the app to log where people stall (e.g., opens app but doesn't log breakfast,
  abandons ingredient-to-recipe flow) rather than relying solely on self-report.

## Post-launch: affiliate / brand partnerships

Introduced **only after public launch**, once paying users already trust the coach. Positioned as
a value-add, not a revenue engine — variance/control risk (commission rates and programs can change
or disappear) plus trust risk (recommendation credibility drops if perceived as pay-to-recommend)
rule out affiliate as a core revenue foundation.

Rollout shape:
1. Start narrow — one or two supplement categories tied directly to app features (e.g. magnesium,
   creatine tied to recovery/workout logic).
2. Curated-marketplace framing, not generic ads — "recommended for your specific plan," ideally via
   small negotiated brand partnerships rather than a single broad affiliate network.
3. Timed around milestones (e.g. after first month of consistent logging), not constant/ambient.
4. Expand categories gradually only once specific partnerships are shown to convert well with this
   audience.

## Competitive context (informing pricing confidence)

No direct competitor combines individualized dual coaching plans with a shared daily couples habit.
Closest adjacents (Nutrola — nutrition-only, couples-adjacent, see below; Sweatmates, FitWithLove —
couples workout apps but accountability/guided-routine only, no personalization) are all small-scale
relative to Nutrola, though Nutrola itself isn't couples-*specific* — see `Competitive_Landscape_
Addendum.md` §1a for the full writeup (added 2026-08-09) and the one correction it makes to that
doc's core-gap claim: Nutrola already does reactive per-partner portion-splitting from a shared
recipe, at 2M+ users, which narrows (doesn't eliminate) this project's Portion Splitter
differentiation to "prescriptive, macro-target-driven, and coaching-integrated" rather than "the
only one letting two people split a recipe."

**Industry benchmarks — verified 2026-08-09, both sourced:**
- [Adapty State of In-App Subscriptions 2026](https://adapty.io/state-of-in-app-subscriptions/):
  Health & Fitness leads 12-month **install** LTV at **$1.21**, ahead of Productivity ($1.10) and
  Utilities ($1.09) — confirms the ~$1.20 figure. Also confirms trials boost LTV specifically in
  Health & Fitness (along with Utilities and Education) while hurting it in Productivity and
  Lifestyle; Health & Fitness leads trial-to-paid conversion at 35.0%.
- [RevenueCat State of Subscription Apps 2026](https://www.revenuecat.com/state-of-subscription-apps):
  reports a *different* metric — **payer** LTV, not install LTV — where Health & Fitness also
  leads (median $16.44, upper quartile $31.12), plus annual plans dominating revenue mix (68%,
  vs. weekly plans leading most other categories) and trial conversion at 6.9% median (23%+ for
  top performers). The two reports measure different things (install LTV vs. payer LTV); both
  independently point the same direction, but shouldn't be read as the same number restated
  twice.

Together these support leaning into an annual-plan option once out of beta (matches this
category's dominant pattern) and confirm trials are worth the earlier-flagged "revisit once out
of beta" open question, not a risk specific to this app.

## Open questions / not yet decided

- **Free tier scope/cap mechanism** (2026-08-09, explicitly deferred per Chris) — the biggest
  open item here. Needs real beta feedback on where people actually stall before locking in a
  mechanism (feature cap, usage cap, time cap, or some combination). Instrument beta usage
  specifically to inform this, not just habit-formation tracking already planned in the Beta
  structure section above.
- Exact couples-bundle discount percentage.
- Whether a post-beta free trial (14–30 days of full paid tier) sits before the capped free tier,
  as discussed but not finalized — the verified Adapty/RevenueCat data above suggests trials are
  likely worth it in this category specifically, which should inform this decision once made.
- Specific brand/affiliate partners to approach post-launch.
