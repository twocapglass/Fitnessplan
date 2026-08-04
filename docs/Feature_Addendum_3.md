# Feature Roadmap Addendum 3 — Joint Warm-Up/Breathing/Stretching, No Stakes Mechanics, Tone Guidance

One feature addition, one permanent design constraint, and one brand-voice note. The first
two go in `Feature_Roadmap.md`; the third goes in `Brand_Identity_Marketing.md`.

---

## 1. Joint warm-up, breathing & stretching (attach to any couples session)

**What:** Whenever a couples exercise is started — not only the weekly Couples Harmony
Workout, any joint session — offer an optional 5-minute warm-up, a short anti-stress
breathing exercise, and a stretching session, both partners doing it together. Content should
target each person's actual physical complaints (lower back, sore feet, tight neck, etc.),
not generic content.

**Explicitly not this:** a mindfulness program, a meditation library, a "how present did you
feel" reflection prompt, or anything that scores or comments on how in-tune someone is with
their body. Purely functional: loosen up, breathe, stretch, done. Fully skippable, one tap
either way, no follow-up questions attached to the choice.

**Depends on:** the Exercise Library (already scoped) and a small onboarding addition (below).
This is a refinement of the existing "Couples Harmony Workouts" bookend-recovery concept, not
a new system — generalized from "part of the weekly Harmony session" to "available on any
couples session," and made symptom-targeted instead of generic.

**Suggested placement:** wherever Couples Harmony Workouts currently lives — update that
section's existing "bookend recovery" bullet rather than adding a disconnected new one. Cross-
reference the Exercise Library section, since this reuses that same table rather than
introducing new infrastructure.

**Technical design:**
- No new table. Extend the Exercise Library's `category` field to include `warmup`,
  `breathing`, and `stretching` alongside strength/cardio/mobility, and add a `target_area`
  tag (lower_back, feet, neck, shoulders, hips, general) so content can be matched to what a
  person actually reported.
- Onboarding addition (small, casual, revisitable — not one-time): "Where do you tend to
  carry tension or discomfort?" — multi-select (lower back, neck, feet, shoulders, hips,
  none), deliberately kept separate from the existing injuries/medical question. An injury is
  a specific event or diagnosis; "my neck gets tight at a desk" is a normal, minor, everyday
  thing and shouldn't be asked about with the same weight. Editable anytime, not locked to
  the initial survey.
- When a couples session starts, the app checks both partners' tension-area answers and
  offers a short warm-up/breathing/stretch set pulled from the library matching those areas —
  a shared lower-back stretch if either partner flagged it, a neck/shoulder set if flagged,
  otherwise a general set. One-tap "add 5 minutes" or "skip to workout" — no explanation
  required either way.
- Reuses the session timer (already scoped) for the warm-up/stretch portion the same way it
  times the main workout.

---

## 2. Permanent design constraint: no stakes, wagers, or bets

Add this to the closing safety/design-constraints section of `Feature_Roadmap.md`, alongside
the existing allergy and privacy notes — same category (a hard rule, not a default that could
be revisited feature-by-feature):

> **No stakes, wagers, or penalty mechanics, anywhere in the app, under any framing.** Some
> competitor apps in this category (see `Competitive_Landscape_Addendum.md` §3–4) use
> missed-goal penalties or partner wagers as their core engagement loop, and it appears to
> work for at least one of them. It's deliberately excluded here — not deprioritized, not
> "off by default," excluded. Motivation design in this app stays cooperative and
> reward-based only: positive reinforcement, shared goals, no mechanic where one partner owes
> the other something for falling short.

This supersedes the earlier "cooperative by default, stakes opt-in if ever added" framing
from the competitive addendum — that framing is now wrong and shouldn't be carried forward.

---

## 3. Brand-voice note (add to `Brand_Identity_Marketing.md`)

The recovery/mindfulness content that item 1 introduces is exactly the kind of feature that
tends to drift into a tone this app shouldn't have. Worth stating explicitly, since it'll
matter the moment someone writes actual copy for a breathing exercise or a stretch
description:

> **Recovery content (warm-ups, breathing, stretching) should read like the rest of the
> app's coaching voice — direct and practical — not like a meditation app.** Compare the
> existing kettlebell instructions ("keep your chest up, push your hips back") to how a
> typical wellness app would phrase a stretch ("gently invite length into your spine as you
> breathe into the stillness"). This app uses the first register, always. No "journey,"
> "mindful," "invite," "release," or similar wellness-app vocabulary. A stretch gets named for
> what it does ("lower back release, 60 seconds") and described in plain instructions, the
> same way the kettlebell exercises already are. The goal is a happy medium between
> "no recovery content at all" and "full wellness-app aesthetic" — useful and frictionless,
> not aesthetic or performative.
