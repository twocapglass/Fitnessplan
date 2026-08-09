# AI Guardrails and Spend Control Addendum

**Status:** New — addition to `AI_Model_Strategy_Addendum.md`. Covers scope enforcement for
free-text coach and meal-planning chat, and hard per-user spend caps.

## The problem

Two areas of the app allow free-text or free-speech input directly to the AI: the coach chat,
and the meal-planning "ask a question" flow. Structured, preset-based inputs (selecting
ingredients, picking workout constraints) are naturally bounded by the UI, but free text is not,
so two risks need separate handling: users asking off-topic questions (burning tokens on
non-product use), and users simply over-using the AI beyond what a subscription should
reasonably cover.

## Layered scope-checking (cheapest check first, escalate only if needed)

**Layer 1 — static rules file check (no AI call, effectively free):**
A maintained markdown or structured rules file defines what is in-scope: fitness, nutrition,
recipes, workouts, medical adaptation relevant to the user's plan, coach-related conversation.
Incoming free text is checked against this file first, using simple pattern or keyword matching,
before any model is called at all. Clearly in-scope requests (matching known patterns, e.g.
"can I swap chicken for tofu") can potentially skip straight to the appropriate tier without
even needing Layer 2. Clearly out-of-scope requests (no relevant terms at all) can be rejected
immediately with no AI call and no token cost.

**Layer 2 — cheap classification model (only for ambiguous cases):**
If Layer 1 can't confidently decide, for example, phrasing the rules file doesn't anticipate,
a Tier 1 cheap model (Haiku-class or equivalent) runs a fast "is this in scope: yes or no"
classification before the real query is allowed through. This costs a small fraction of a cent,
far cheaper than letting an ambiguous query reach a Tier 2 or Tier 3 model only to find out it
was off-topic.

**Layer 3 — the actual task model (Tier 1, 2, or 3 depending on task complexity):**
Only requests that pass Layers 1 and 2 reach the model tier appropriate to the task itself, per
the tiering already defined in the AI Model Strategy Addendum.

This layered approach means the vast majority of requests, both the clearly-fine ones and the
clearly-off-topic ones, never need to invoke a classification model at all, only genuinely
ambiguous edge cases pay that small extra cost. The rules file itself becomes a living document,
updated as real user queries reveal gaps in what it anticipates.

## Hard per-user spend cap

Independent of scope-checking, each user account tracks cumulative token spend (converted to
a dollar or cent equivalent) over the current billing period. Once a user crosses a defined
ceiling:

- Further free-text AI calls are throttled or blocked for the remainder of the period.
- Structured, database-retrieval-based features (which cost no or minimal tokens) can remain
  available even if the cap is hit, since those aren't the abuse vector.
- The user sees a clear, non-punitive message, e.g., framed as "you've reached your coach
  conversation limit for this period," rather than a silent failure.

The cap level itself needs to be set based on real Tier-2/Tier-3 usage data once the beta or
early paid cohort establishes what normal usage actually looks like, current data isn't
sufficient to set a sensible number yet.

## Self-learning rules file (Layer 1 evolves over time)

The Layer 1 rules file is not static. Every time Layer 2's classifier resolves an ambiguous
case, in or out of scope, that outcome is committed back into the rules file as a new known
pattern. Over time this means fewer queries ever need to reach Layer 2 at all, since the file
progressively learns to recognize phrasings it previously couldn't classify on its own.

This creates a compounding cost saving: classifier calls should trend downward over the life of
the app as real user query patterns accumulate into the rules file, rather than staying flat.
It also means the rules file effectively becomes a growing artifact of real usage, worth
treating similarly to the exercise and recipe database, as a living asset that improves the
product's efficiency the more it's used.

Practically, this needs a lightweight write-back step after every Layer 2 classification: append
the query pattern and its resolved in/out-of-scope verdict to the rules file (or a structured
store backing it), ideally with enough generalization that near-identical future phrasings match
without needing another classifier call.

## Why this matters for the monetization model

This closes the loop on the "low margin, high volume" philosophy: without scope enforcement and
a hard cap, a small number of heavy or off-topic users could consume a disproportionate share of
the AI budget that the flat, low subscription price is built around, undermining the entire
volume-based economics.

## Open questions / not yet decided

- Exact wording and structure of the Layer 1 rules file (needs drafting, likely iterative based
  on real query logs).
- Numeric spend cap per user per billing period (needs real usage data from beta or early paid
  cohort before this can be set sensibly).
- Whether the cap should be a hard block or a soft throttle (e.g. slower responses, cheaper
  model only) once reached.
- Whether cap and scope-check logic differ between the coach chat and the meal-planning
  question flow, or share one implementation.
