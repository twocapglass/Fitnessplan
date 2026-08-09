# AI Model Strategy Addendum

**Status:** New — companion to `Cost_Model_Addendum.md`. Covers how AI model choice and task
routing are used to minimize token spend while keeping quality where it matters.

## Core philosophy

Not every AI task in the app deserves the same model. Cheap, fast models handle high-volume
routine work; the more capable (and more expensive) model is reserved for genuinely novel
reasoning. This directly supports the "low margin, high volume" monetization philosophy, since
AI cost is the one infrastructure line that scales with usage per user (see Cost Model Addendum).

**Two goals, not one (2026-08-09, per Chris):** task-to-tier routing exists to (1) minimize
token spend and (2) buy uptime resilience — if a specific tier's provider has a service
incident, a task can fail over to another model assigned to that same tier instead of the whole
feature going down. The abstraction layer below is what makes both goals achievable with the
same piece of infrastructure, so it isn't optional scaffolding, it's load-bearing for both.

This also argues for building an **abstraction layer** rather than calling one provider's API
directly throughout the app. A thin internal interface, "generate a recipe," "assess plan fit,"
"parse a business card," sits between app code and whichever model actually executes it. That
way, swapping providers or model tiers later is a config change, not a rewrite.

## Why normalized data helps here

Because exercises and recipes are saved as individual reusable records rather than whole plans
(per architecture discussion), most day-to-day plan assembly becomes retrieval and selection
from the growing database, not fresh generation. Retrieval costs no tokens at all. This means
the AI is only actually invoked for the reasoning step, deciding which existing pieces fit this
person or couple, not regenerating content that already exists. Token spend should fall over
time as the database grows and covers more common cases.

## Suggested task-to-model tiering

**Tier 1 — cheap and fast (routine, high-volume, low-reasoning tasks):**
Retrieval-and-slotting, tagging or classifying a saved recipe or exercise, simple validation
checks, basic text formatting. Candidates: Claude Haiku, Gemini Flash-Lite, GPT-5 Mini. These
run at a small fraction of a cent per typical request, some over ten times cheaper per token
than flagship models.

**Tier 2 — mid-tier (moderate reasoning, still frequent):**
Assembling a day's or week's plan from the existing database for a specific person, general
coaching chat replies, adapting an existing recipe for a portion-size change. Candidates: Claude
Sonnet, Gemini Flash (standard), GPT-5 Mini-class reasoning variants.

**Tier 3 — flagship (infrequent, high-value reasoning):**
Onboarding, where the AI builds someone's first personalized plan from scratch with real
individualization, medical adaptation reasoning (exercise substitutions for conditions,
supplement interactions with medication), and any genuinely novel recipe or workout the database
has no near-match for. Candidates: Claude Opus, GPT-5, Gemini Pro. Used sparingly, since these
cost several times more per token than Tier 1 and Tier 2 models.

**Vision/OCR (business card scanner):** a distinct category, worth benchmarking separately since
cost-per-image differs from text token pricing, and may already be well served by AI Builder OCR
as previously planned rather than a general LLM call.

## Illustrative token pricing (per million tokens, input / output, August 2026 snapshot)

These move constantly, so this table is a snapshot to size the *relative* gap between tiers,
not a number to lock into code. Converted to EUR at €1 ≈ $1.156 (2026-08-09 spot rate) since
Chris is EU-based — USD originals in parentheses.

- Cheap tier: roughly €0.09–0.22 input (9–22 cents), €0.35–1.75 output (40 cents–$2).
- Mid tier: roughly €0.85–2.60 input ($1–3), €4.30–13 output ($5–15).
- Flagship tier: roughly €4.30–21.60 input ($5–25), €21.60–86.50+ output ($25–100+) for the
  most premium models.

The gap between cheapest and most expensive tier is routinely tenfold to twentyfold, which is
exactly why routing matters, sending an onboarding-scale task to a Tier 1 model would produce
worse output, but sending a routine tagging task to a Tier 3 model wastes most of the token
budget for no quality gain the user would notice.

## Provider interchangeability

Keeping the abstraction layer provider-agnostic (rather than hard-coded to Claude specifically)
gives two practical benefits: the ability to route each tier to whichever provider is cheapest
or best-performing for that task type at any given time, and resilience against any single
provider's pricing or availability changes. This doesn't mean multi-provider from day one, it
means designing the interface so switching later doesn't require touching app logic.

## Cost-saving techniques independent of provider choice

- **Prompt caching:** reusing repeated context (e.g. a user's profile, dietary constraints, or
  standing plan rules) can cut input costs dramatically since cached input is billed at a steep
  discount versus fresh input across providers.
- **Batch processing:** for non-real-time tasks (e.g. periodic re-tagging of database entries,
  nightly plan-quality checks), batch APIs typically halve token cost versus real-time calls.

## Open questions / not yet decided

- Concrete decision on which specific models fill each tier at launch (needs hands-on quality
  testing against actual recipe/workout generation tasks, not just pricing).
- Whether to build the abstraction layer in-house or use an existing LLM-routing/gateway tool.
- Rough estimate of tokens-per-interaction and interactions-per-user-per-week, to translate this
  tiering strategy into an actual per-user cost projection (flagged already in Cost Model
  Addendum as an open item).
- **How to implement tier-to-model assignment testing during beta (2026-08-09, per Chris):**
  Chris's working hypothesis is that a model at or below Sonnet-level capability may be
  sufficient for every task in this app, including what's currently sketched as Tier 3
  (onboarding plan generation, medical-adaptation reasoning) — meaning the flagship tier
  above Sonnet-class might turn out to be unnecessary engineering/cost surface rather than a
  real requirement. Not decided either way; needs real beta data, not a guess, before locking
  in. Practical shape this testing needs (not yet designed):
  - Log the task type, assigned tier, actual model used, and some usable quality signal
    (explicit user feedback via `content_feedback`/`workout_feedback`, or a coach-side
    self-critique score) for every AI call during beta, not just token cost.
  - Specifically instrument the current Tier-3 candidate tasks (onboarding plan generation,
    medical-adaptation substitutions) to run against both a Sonnet-class and a flagship-class
    model in parallel (or A/B across beta households) so quality is compared directly, not
    inferred from cost savings alone.
  - Define what "good enough" means for a plan/substitution *before* running the comparison —
    otherwise there's no objective bar to test the hypothesis against.
  - Feed the result back into this doc's tiering table once beta data exists, rather than
    leaving the Tier 1/2/3 candidate lists above as a launch-day guess.
