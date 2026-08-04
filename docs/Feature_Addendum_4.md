# Feature Roadmap Addendum 4 — Voice/Text Enrichment for Post-Workout Questionnaire

Extends the existing post-workout questionnaire item (from Addendum 2) rather than adding a
new feature. Placement: wherever that questionnaire currently lives in the doc — this is a
refinement of it, not a separate section.

---

## What this adds

An optional "want to tell your coach more?" step, offered *after* the fast slider/icon
questionnaire, not instead of it. Two ways to answer: type, or speak and have it transcribed.
Either produces a free-text note; nothing about this changes the default fast path, which
stays sliders/icons, done in under 10 seconds.

**Why hybrid, not a replacement:** sliders capture clean structured signal fast; free text
captures nuance sliders can't (severity/location/context in one sentence — "lower back was
fine warming up, only bothered me on the last few reps"). Forcing a choice between them loses
something either way. Offering depth as strictly optional, on top of a fast default, gets
both.

---

## Technical design

**Transcription: on-device, not a cloud API.** Use the platform's native speech-to-text
(Apple's Speech framework on iOS, Android's SpeechRecognizer) rather than a cloud
transcription service. Two independent reasons converge on the same answer here:

- **Cost:** free, versus a small but nonzero per-minute charge for a cloud STT API.
- **Privacy:** the audio itself never leaves the device — only the resulting text does. A
  cloud STT service would be a third-party subprocessor requiring disclosure in the privacy
  policy and DPA; on-device transcription avoids that entirely. Given the app's stated
  GDPR-strictness, this is the clear choice, not a close call.

**Extraction: a small Claude Haiku call, only on the resulting text.** Once transcribed (or
typed) text exists, an optional lightweight extraction pass pulls structured signals — pain
location, mood shift, a notable quote — into the same `workout_feedback` fields already
defined (Addendum 2), rather than leaving the note as unused opaque text. Suggested schema
addition to `workout_feedback`:

```
workout_feedback
  ...(existing fields from Addendum 2)...
  raw_note (text, nullable) -- the transcribed/typed note itself, stored as-is
  note_source ('voice' | 'text' | null)
```

**Token cost: negligible, confirmed, not a constraint on this design.** Claude Haiku 4.5
pricing is $1 per million input tokens / $5 per million output tokens. A typical note (~150
words transcribed) plus extraction-instruction overhead runs roughly 500–700 input tokens and
100–150 output tokens per note — on the order of $0.001–0.002 per note. Even daily use by
every household for a year sits well under $1/household/year, and doesn't meaningfully move
the existing AI cost line already modeled in `Brand_Identity_Marketing.md`. This should not be
a factor in whether or how often to offer this feature.

---

## Privacy treatment

Free-text emotional/physical notes are at least as sensitive as the progress pictures already
covered by a privacy note elsewhere in the doc — arguably more so, since an open-ended
reflection can reveal more about someone's state than a mood slider ever would. Same
treatment applies:

- Private by default, never entering any community/public feature.
- Deletable, same as any other personal data (Stage 0's data-export/deletion work covers this).
- Be conservative about how much raw note content gets fed back into future Coach prompts
  versus simply stored for the person's own history — the extracted structured signals
  (pain location, mood) are the part that should drive Coach suggestions; the raw note itself
  is primarily for the person's own record, not necessarily something that needs to round-trip
  through every future Coach conversation.
