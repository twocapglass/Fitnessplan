# Cost Model Addendum

**Status:** Companion to `Monetization_Model_Addendum.md`. Covers infrastructure and
platform costs across web, iOS, and Android, from pre-launch through scale.

**2026-08-09 — converted to EUR** (Chris is EU-based; all figures below now lead with EUR).
Every vendor here (Apple, Google, Supabase, Vercel, Expo, RevenueCat) lists and bills in USD by
default, so the EUR figures are a planning approximation at **€1 ≈ $1.156** (spot rate on
2026-08-09), not a vendor-quoted EUR price — actual invoiced amounts will still fluctuate with
FX unless/until a vendor is confirmed to bill in EUR directly. Re-check the rate before treating
any of these as a firm budget number; USD originals are kept in parentheses for traceability.

## One-time / upfront costs

- Apple Developer Program: **€86/year** ($99/year, recurring annually, required to submit and
  keep the iOS app live).
- Google Play developer registration: **€22** ($25, one-time only).
- Total upfront cash outlay to be able to ship to both stores: roughly **€107** ($124) in year
  one, then €86/year after that for the Apple renewal alone.

## Beta-phase costs (closed beta, 12 weeks, small user count)

At beta scale, every core piece of infrastructure has a free tier generous enough to cover it:

- Supabase: free tier covers up to 500 megabytes database and 50,000 monthly active users,
  comfortably enough for 15 to 30 beta couples.
- Vercel: free Hobby tier covers the web app for personal or pre-revenue use.
- Expo EAS: free tier includes 15 Android and 15 iOS builds per month, enough for beta build
  cadence.
- RevenueCat: not needed during beta since monetization is switched off entirely per the
  beta plan in the Monetization Model Addendum.

**Beta-phase infrastructure cost: effectively zero, beyond the one-time store fees above.**

## Post-launch fixed monthly floor

Once out of beta and running as a real product, expect these to convert to paid tiers:

- Supabase Pro: **€22/month** ($25, covers the first project; additional projects, e.g.
  separate staging environment, are **€9/month** ($10) each).
- Vercel Pro: **€17/month** ($20) per seat. As a solo developer this is one seat.
- Expo EAS Starter: **€16/month** ($19) once build volume exceeds the free allowance, includes
  **€39** ($45) of build credit.
- RevenueCat: remains free until gross tracked monthly revenue exceeds **€2,165** ($2,500),
  then a small percentage fee applies on top of that.

**Estimated fixed floor once live: roughly €60–78/month** ($70–90), before any revenue-linked
fees kick in. This stays flat across a meaningful growth range since none of these charge
per-user until real scale is reached.

## Variable / scaling costs

- **Claude API (AI coach, recipe generation, OCR business-card parsing):** priced per token,
  current standard rate roughly **€2.60/million input tokens and €13/million output tokens**
  ($3 / $15) on the mid-tier model. This is the one cost that scales directly with usage per
  user, so it is the main variable to monitor as the user base grows, and is the clearest link
  back to the "marginal cost scales with revenue" philosophy in the Monetization Model
  Addendum. *(See `AI_Model_Strategy_Addendum.md` for the 3-tier routing model this rate sits
  inside — this line is the mid tier only, not the full cost picture.)*
- **Supabase overages:** database size, storage, egress, and monthly active users beyond
  Pro-tier allowances bill incrementally rather than in large steps.
- **RevenueCat fee:** percentage-based only above the €2,165 ($2,500) monthly revenue
  threshold, so this scales proportionally with revenue rather than being a fixed cost risk.
- **App store commission:** standard 30 percent, reduced to 15 percent for smaller developers
  via Apple's and Google's small business programs (worth enrolling in as soon as eligible,
  since revenue will be well under the qualifying threshold at launch).

## Summary shape

Upfront cost is trivial, about **€107** ($124) total. Beta cost is effectively zero.
Post-launch fixed floor is a stable **€60–78/month** ($70–90) regardless of small fluctuations
in user count. The only costs that genuinely scale with growth are Claude API usage per active
user and app store commission on revenue, both of which map cleanly onto the "low margin, high
volume" philosophy already agreed in the Monetization Model Addendum, since the biggest scaling
cost is directly tied to how much a user actually engages with the AI coach, not a fixed
infrastructure tax.

## Open questions / not yet decided

- At what user count Claude API costs per active user should be modelled precisely (needs
  assumptions on average tokens per coaching interaction and interactions per user per week —
  see `AI_Model_Strategy_Addendum.md`'s open item on beta-testing the tier-to-model assignment).
- Whether to enroll in Apple's and Google's small business programs immediately at launch or
  wait until revenue approaches the standard-rate threshold.
- Whether any of these vendors should be pushed to bill in EUR directly once volume justifies
  it, to remove FX exposure from the fixed floor.
