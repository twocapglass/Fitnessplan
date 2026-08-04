# Feature Roadmap Addendum 5 — Universal Voice/Text Coach Input

Generalizes Addendum 4 from "a post-workout note feature" into a shared capability available
anywhere the Coach is invoked — recipe suggestions, workout suggestions, general Coach
questions, the post-workout note itself. Same reasoning as `content_feedback` and the session
timer elsewhere in the doc: build the underlying capability once, wire it into every touchpoint,
rather than each feature growing its own bespoke text/voice input.

---

## What this adds

A shared text-input-plus-microphone component, usable wherever the Coach can be asked
something, replacing the need for each feature to build its own version. Concrete first
application, since it's the example that prompted this: **recipe suggestions**. Right now,
getting a suggestion means working through dropdowns (cuisine, allergy-safe, kid-safe, prep
time). Adding free text/voice alongside that lets someone just say "something quick with
chicken that isn't spicy" instead.

**Keep the dropdowns — add this alongside them, not instead of them.** Same hybrid principle
as Addendum 4: structured filters are genuinely faster for a narrow, well-defined ask ("kid-safe,
under 20 minutes"); natural language is better for something more specific or harder to
express as filter checkboxes ("something my partner will actually eat that isn't the usual
chicken and rice"). Forcing everyone through one mode loses whichever one they'd have
preferred.

---

## Technical design

**Reuses Addendum 4's transcription pipeline directly** — on-device speech-to-text, free,
audio never leaves the device, text is what actually gets sent anywhere. No new transcription
infrastructure needed; this is the same component, made available in more places.

**Screen-scoped, not a general chat-anywhere box — at least initially.** A free-text field
opened from the Recipe Browser already carries useful context: whatever's typed there is a
recipe request, not a workout request or a general question. Routing on *where* the input was
opened, rather than building full intent-classification to figure out what any arbitrary
message is about, is simpler and gets most of the value. A more general "ask your coach
anything, from anywhere" mode is a reasonable later extension, not required to ship this.

**Cost profile is different from Addendum 4's note extraction, and worth tracking
separately.** Addendum 4's extraction calls are tiny (a few hundred tokens, a fraction of a
cent). A natural-language recipe or workout *suggestion* is a generation task, not an
extraction task — it needs an actual capable response, which is already the "complex task"
category in the existing Haiku/Sonnet cost routing in `Brand_Identity_Marketing.md`, not a new
cost category. What does change: making free-text/voice an easy, always-available option
alongside filters likely increases how often the Coach gets invoked at all, since it lowers
the friction to ask. Worth keeping an eye on relative to the existing cost model as this
rolls out, rather than assuming it's cost-neutral just because the per-call pricing hasn't
changed.

---

## Safety note: free text doesn't bypass existing hard filters

Worth stating explicitly, since natural language is exactly the kind of flexible surface where
a hard rule can accidentally get treated as negotiable if it's not enforced at the right layer.
If someone types or says a request that conflicts with a hard-exclusion constraint already on
file — a recipe request that would involve a logged allergen, an exercise request that
conflicts with a logged contraindication — **the Coach applies the same hard exclusion it
would via the structured filters, regardless of how the request arrived.** Free text is a more
flexible way to ask, not a way to route around the allergy/contraindication rules already
established elsewhere in this document. This should be enforced in the query-construction
layer (whatever turns a free-text request into an actual recipe/exercise lookup), not left to
the model to catch case-by-case in conversation.
