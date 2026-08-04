# Exercise Library Template — How to Fill It In

Companion guide for `exercise_library_template.csv`. Fill in the CSV (Excel, Google Sheets, or a
plain text editor all work fine), then tell me it's ready — I'll read the file directly from the
repo and turn it into a migration. No need to paste the content back into chat.

**Before you start:** delete the four example rows already in the file (they're marked
`EXAMPLE ROW` in the `notes` column) once you understand the pattern — they're there to show the
format, not meant to be imported for real.

**One row per exercise.** Every barbell/dumbbell/kettlebell/machine version of the same movement
is its own separate row — see "movement_family" below for how they stay linked as interchangeable
options without being the same row.

---

## Columns

| Column | Required? | What goes here |
|---|---|---|
| `name` | **Required** | The exercise's name, e.g. `Barbell Sumo Deadlift`. Keep it specific enough to tell equipment variants apart. |
| `category` | **Required** | Exactly one of: `strength`, `cardio`, `mobility`, `warmup`, `breathing`, `stretching`. |
| `discipline` | Optional | Cross-cutting labels that don't fit neatly into one category — `yoga`, `pilates`, `calisthenics`, `physical_therapy`, etc. Multiple values allowed (semicolon-separated). Leave blank if it's just a plain strength/cardio movement — most exercises won't need this. |
| `muscle_groups` | Optional | Which muscles it works, e.g. `glutes;hamstrings;quads`. Free text, semicolon-separated — use whatever names make sense to you, don't worry about anatomical precision. |
| `equipment_required` | Optional | What's needed, e.g. `kettlebells`, `barbell`, `dumbbells`, `resistance_bands`, `treadmill`, `gym_machine`, `yoga_mat`. Leave blank for bodyweight-only exercises. Semicolon-separated if more than one item is needed. Free text — new equipment types are fine, no fixed list. |
| `space_requirement` | Optional | Where it can be done: `living_room`, `garage_gym`, `full_gym`, `outdoor_park`. Semicolon-separated if it works in multiple. Leave blank if it works basically anywhere. |
| `difficulty_level` | Optional | One of: `beginner`, `intermediate`, `advanced`. |
| `movement_family` | Optional, but see below | A short slug shared by every equipment variant of the *same movement* — see the dedicated section below. This is the important one to get right. |
| `parent_exercise_name` | Optional | Only fill this in if this exercise is specifically an **easier, harder, or safer version of another exercise already in your list or already in the database** — see below for how this differs from `movement_family`. Most rows should leave this blank. |
| `contraindication_tags` | Optional | What condition this exercise should be avoided for, e.g. `lower_back`, `knees`, `shoulders`, `wrists`, `neck`. Semicolon-separated. This is informational for now — nothing auto-excludes on it yet — but worth capturing while you're thinking about each exercise anyway. |
| `target_area` | Optional | Mainly for `warmup`/`breathing`/`stretching` category exercises: which tension area it addresses — `lower_back`, `feet`, `neck`, `shoulders`, `hips`, `general`. Semicolon-separated. Leave blank for regular strength/cardio exercises. |
| `instructions` | Optional but recommended | Plain-language how-to. Doesn't need to be exhaustive — a few sentences is plenty. If a cell needs a comma, wrap the whole cell in double quotes (spreadsheet apps do this for you automatically). |
| `notes` | Optional | Anything you want to flag for me — "not sure this equipment tag is right," "double check with a physio," whatever. Won't be imported as exercise data, just read by me. |

---

## `movement_family` vs. `parent_exercise_name` — the distinction that matters most

These answer two completely different questions, and mixing them up is the one mistake worth
avoiding (I made this exact mistake once already while seeding the first batch — see the worked
example below).

**`movement_family` asks: "what else could go in this exact slot in a workout?"** — same
fundamental movement, different equipment. A barbell sumo deadlift, a dumbbell sumo deadlift, and
a kettlebell sumo deadlift all get `movement_family: sumo_deadlift` — three separate rows, one
shared tag, all mutually interchangeable regardless of which equipment a household has.

- **Rule of thumb:** would this same tag still make sense if you swapped the equipment for
  something else entirely? If yes, it's a `movement_family`. Name it after the *movement*, never
  the equipment — `sumo_deadlift`, not `kettlebell_sumo_deadlift`.

**`parent_exercise_name` asks: "is this specifically an easier/harder/safer version of one
other named exercise?"** — a substitution relationship, usually for injury or ability reasons.
Chris's actual kettlebell swing → sumo deadlift substitution (made manually for his back) is the
canonical example already in the database: Kettlebell Sumo Deadlift's `parent_exercise_name` is
`Kettlebell Swing`, because the swing is the higher-risk/harder version and the sumo deadlift is
the safer substitute for that specific person — **not** because they use the same equipment (they
do, but that's coincidental here, not the reason for the link).

- **These are genuinely different movements**, not equipment variants of the same one — a swing
  is ballistic (uses momentum), a sumo deadlift is controlled. That's exactly why this one is a
  `parent_exercise_name` relationship and not a `movement_family` one.
- Leave this blank unless you specifically know of a harder/easier/safer counterpart. Most
  exercises won't have one worth recording.

**If an exercise doesn't clearly fit either question, leave both columns blank.** Don't force a
grouping that doesn't exist yet — it's easy to add later once there's a real variant to link to.

---

## When you're done

Save the file and let me know — I'll read `exercise_library_template.csv` directly, check for
anything that looks like a mistake (an equipment name baked into a `movement_family`, a
`parent_exercise_name` that doesn't match anything, etc.), ask you about anything ambiguous, and
turn the rest into a migration the same way I did for the first 12 exercises.
