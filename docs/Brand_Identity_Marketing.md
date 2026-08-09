# Brand Identity, Marketing & Legal — Consolidated

---

## 1. Naming

Candidates from Notes 5, with a practical filter applied:

| Name | Read | Risk |
|---|---|---|
| Cadence | Rhythm, pacing, sustainable | **High collision risk** — several existing fitness/health apps use this name or close variants |
| Resonance | Two people on one wavelength | Lower collision risk, less immediately legible as a fitness app |
| Unison | Two bodies, one plan | Lower collision risk, clear metaphor |
| Tether | Anchored connection | Some collision risk (used in crypto/finance contexts — could hurt App Store search) |
| Kith | Household, hearth | Low collision risk, less discoverable via search (unusual word) |
| Pulse | Vital, direct | **High collision risk** — extremely common health-app name |
| Cohort | Team approach | Low collision risk, reads slightly clinical/corporate for a couples app |

**Recommendation:** before design time goes into any of these, run an actual App Store
search and a USPTO/EUIPO trademark search on the top 2–3 choices. Given the collision risk
flagged above, **Unison** or **Kith** are the safer starting points of the seven — but this
is a naming preference call for you and Martina to make, not something to over-index on my
read of "risk."

**Subtitle formulas** (from Notes 5, still good):
- `[Name] — Household AI Coach`
- `[Name] — Shared Fitness & Meal Plans`
- `[Name] — Health & Meals for Couples`

---

## 2. Visual identity

Two design languages exist in the source material and should not both survive:

- **Notes 5 palette:** Oatmeal Cream `#F9F6F0`, Warm Sage `#7A9A8B`, Terracotta `#C87D55`,
  Charcoal `#2D3748` — warm, soft, "wellness" register.
- **Actual shipped prototype:** Modernist system — flat red-on-grey (`#f3f2f2` ground,
  `#201e1d` ink, `#ec3013` accent), Archivo typeface, zero corner radius, 2px dividers.

These read as two different products. The shipped Modernist system is distinctive,
already-built, and differentiates from the sea of soft-pastel wellness apps in the App Store
— that's a real positioning advantage, not just an aesthetic preference. **Recommendation:
keep the Modernist system as the actual brand**, and treat the Notes 5 palette as an
alternate concept that was explored and set aside. Retroactively fitting a warm oatmeal
palette onto an app that's already built flat-red-on-grey is wasted design effort with no
clear payoff.

*(2026-08-02 note: the auth-gate sign-in/join-approval UI added during the auth work keeps
this same Modernist system — same ink/ground/accent colors, Archivo, 2px borders, uppercase
labels — so the brand stayed consistent through that work.)*

### Voice & tone (added 2026-08-04)

Applies to any copy written for the app, but flagged here specifically because of Stage 6's
new joint warm-up/breathing/stretching feature (`Feature_Roadmap.md`) — recovery/mindfulness
content is exactly the kind of feature that tends to drift into a tone this app shouldn't have.

**Recovery content (warm-ups, breathing, stretching) should read like the rest of the app's
coaching voice — direct and practical — not like a meditation app.** Compare the existing
kettlebell instructions ("keep your chest up, push your hips back") to how a typical wellness
app would phrase a stretch ("gently invite length into your spine as you breathe into the
stillness"). This app uses the first register, always. No "journey," "mindful," "invite,"
"release," or similar wellness-app vocabulary. A stretch gets named for what it does ("lower
back release, 60 seconds") and described in plain instructions, the same way the kettlebell
exercises already are. The goal is a happy medium between "no recovery content at all" and
"full wellness-app aesthetic" — useful and frictionless, not aesthetic or performative.

---

## 3. Marketing strategy (from Notes 4/5, retained — this thinking is solid)

### A. Short-form video (TikTok / Instagram Reels)
Core angle: household friction, resolved. Concrete hooks that visualize the actual product
(portion splitting, one shared shopping list) outperform generic fitness-motivation content
for an indie app with no ad budget.

### B. Micro-influencer gifting
Free lifetime access to 50–100 micro-creators (5k–25k followers) in meal-prep/couples-fitness
niches. High-trust, low-cost relative to sponsored posts.

### C. Build-in-public
`r/Fitness`, `r/MealPrepSunday`, `r/SideProject`, `r/ReactNative` (once the RN migration
happens — that subreddit specifically rewards technical build-in-public content). The "built
this for my wife and me" origin story is a genuine asset — it's true, and it's rare.

**Sequencing note:** none of this marketing should start before Phase 0 (auth) is done.
Driving traffic to a URL where any visitor can read Chris and Martina's actual weight data
is the failure mode to avoid. *(Phase 0 auth/RLS is done as of 2026-08-02 — join-approval
still needs a real end-to-end test with both of you before this sequencing gate is fully
closed; see the handoff notes.)*

---

## 4. Cost & financial model (from Notes 4/5, with adjusted assumptions)

> **2026-08-09 — updated, resolved per Chris:** `Monetization_Model_Addendum.md` and
> `Cost_Model_Addendum.md` are now authoritative; figures below are updated in place rather
> than kept as stale history. Two decisions applied: (1) default to the new pricing — single
> paid tier, **€4–7/mo per person or a couples bundle**, no premium tier, everything included;
> (2) all figures converted to EUR at €1 ≈ $1.156 (2026-08-09 spot rate) since Chris is
> EU-based — see `Cost_Model_Addendum.md` for the same conversion applied to infra costs. The
> AI-cost line below is still an **approximation pending beta data** — `AI_Model_Strategy_
> Addendum.md`'s 3-tier routing model replaces the old binary Haiku/Sonnet split this figure
> was originally built on, and that addendum now carries an explicit open item for testing
> real tier-to-model assignment during beta before this number gets firmed up.

Upfront and infrastructure figures, converted to EUR:

- **Upfront:** Apple Developer (€86/yr) + Google Play (€22 one-time) + domain/privacy page
  (~€10/yr) + dev credits (~€26–43) — **~€144–161**
- **Monthly at 1,000 MAU:** Supabase Pro (€22) + AI API (~€96, still assuming the old
  Haiku/Sonnet split — see caveat above) — **~€118/month** (approximate, pending beta-driven
  recompute)

**Revenue, recomputed at the new €4–7/mo pricing.** Conversion assumptions unchanged (1–3% is
the defensible planning range for an indie app pre-launch, no existing user base or brand
recognition); price is now a range instead of one flat number, so revenue is shown as a range
too rather than false precision at a single point. Couples-bundle discount not modeled here —
would lower the effective per-user figure somewhat but plausibly raise conversion; open item.

| Conversion | Paying users (of 1,000) | Gross revenue (€4–7/mo range) | Net (approx, after 15% App Store fee + ~€118 infra) |
|---|---|---|---|
| 5% | 50 | €200–350 | ~€52–180/mo |
| 2% (conservative) | 20 | €80–140 | roughly breakeven to negative (~€1 to –€50/mo) |
| 1% (bearish) | 10 | €40–70 | **negative** — infra costs exceed revenue |

**Implication, not a reason to stop:** the app doesn't need to be profitable at 1,000 MAU on
day one — it needs to not be *ruinous* while conversion is unproven. The mitigations already
identified (rate limits, hard API spending caps, now the fuller layered approach in
`AI_Guardrails_Spend_Control_Addendum.md`) matter more at low conversion than at high
conversion, because they're what keeps the downside bounded while you find out which
scenario you're actually in.

---

## 5. Risk assessment (from Notes 4, retained with one addition)

| Risk | Level | Mitigation |
|---|---|---|
| Financial | Low | Usage-scaled costs, no fixed infrastructure commitment |
| API cost abuse | Medium | Rate limits per user/day, hard spending caps in Anthropic dashboard, now detailed as a layered scope-check (static rules file → cheap classifier → task model) plus a hard per-user spend cap in `AI_Guardrails_Spend_Control_Addendum.md` |
| Legal/medical liability | Medium | ToS + health disclaimer, hardcoded "not a doctor" system prompt guardrails, cut medical lab uploads |
| **GDPR / special category data** *(added)* | **Medium-High** | Health data (weight, body fat, cholesterol context) is Article 9 special category data. Needs explicit consent flow, documented lawful basis, and confirmation that the Anthropic API plan in use has zero-data-retention terms active, before any user outside your own household. Worth a real lawyer once beta users are non-family. |

---

## 6. App Store compliance notes

- **Guideline 1.4.1 (medical apps):** already correctly avoided by cutting lab-result
  upload/interpretation (Notes 2's own risk assessment). Keep this cut permanent, not
  "V2 roadmap" — reintroducing it later still triggers the same review risk.
- **Guideline 5.1.1 (data collection & storage):** requires a clear, accessible privacy
  policy and in-app account deletion — both on the Phase 0 legal checklist in
  `Product_Roadmap.md`/`Feature_Roadmap.md` (item 0.4: Privacy Policy drafted 2026-08-03 but
  not yet published/linked from the app; in-app account deletion not yet built).
- **Small Business Program (15% commission)** is correctly identified as available for
  developers earning under $1M/year (kept in USD deliberately — that's Apple's own
  program-defined eligibility threshold, not one of this project's cost estimates, so it isn't
  converted like the figures above) — worth applying for as soon as the developer account
  exists, since the discount doesn't apply retroactively.
