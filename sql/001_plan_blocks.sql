-- 001_plan_blocks.sql
create table if not exists plan_blocks (
  id           uuid primary key default gen_random_uuid(),
  household_id uuid,
  person       text not null,
  start_date   date not null,
  end_date     date not null,
  phases       jsonb not null,
  complete_message text not null default 'Block finished',
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

create index if not exists plan_blocks_person_idx on plan_blocks (person);
create index if not exists plan_blocks_dates_idx on plan_blocks (start_date, end_date);

alter table plan_blocks enable row level security;

create policy "read"   on plan_blocks for select to anon using (true);
create policy "insert" on plan_blocks for insert to anon with check (true);
create policy "update" on plan_blocks for update to anon using (true) with check (true);
create policy "delete" on plan_blocks for delete to anon using (true);

insert into plan_blocks (person, start_date, end_date, phases, complete_message) values
('chris', '2026-08-03', '2026-10-23', '[
  {"phase": 1, "label": "Baseline", "weeks": [1, 4], "weekday_rules": {
    "mon": {"type": "train", "title": "KB 12kg · 3×10–12", "sub": "Intervals 4.5 / 6 / 8 km/h",
      "segments": [
        {"k": "Warm-up", "v": "5 min treadmill walk at 4.5 km/h"},
        {"k": "Kettlebell", "v": "12kg — sumo deadlift, box goblet squat, seated halo · 3 sets × 10–12 reps"},
        {"k": "Intervals", "v": "3 cycles: 5 min @4.5 / 5 @6 / 5 @8 / 5 @4.5 km/h"}
      ]},
    "tue": {"type": "train", "title": "KB 12kg · 3×10–12", "sub": "Intervals 4.5 / 6 / 8 km/h", "segments": "@mon"},
    "wed": {"type": "train", "title": "KB 12kg · 3×10–12", "sub": "Intervals 4.5 / 6 / 8 km/h", "segments": "@mon"},
    "thu": {"type": "train", "title": "KB 12kg · 3×10–12", "sub": "Intervals 4.5 / 6 / 8 km/h", "segments": "@mon"},
    "fri": {"type": "train", "title": "KB 12kg · 3×10–12", "sub": "Intervals 4.5 / 6 / 8 km/h", "segments": "@mon"},
    "sat": {"type": "light", "title": "Easy walk", "sub": "20–30 min, no kettlebell", "weeks": [1, 3]},
    "sun": {"type": "rest", "title": "Rest day", "sub": ""}
  }},
  {"phase": 2, "label": "Build", "weeks": [5, 8], "weekday_rules": {
    "mon": {"type": "train", "title": "KB 16kg · 3×10–12", "sub": "Intervals up to 9 km/h",
      "segments": [
        {"k": "Warm-up", "v": "5 min treadmill walk at 4.5 km/h"},
        {"k": "Kettlebell", "v": "Move to 16kg once 12kg ×3×12 feels easy. Same three exercises · 3 sets × 10–12"},
        {"k": "Intervals", "v": "3 cycles, top speed 9 km/h: 5 @4.5 / 5 @6 / 5 @9 / 5 @4.5"},
        {"k": "Core", "v": "Optional 2 × 20–30 sec front plank — only if your back stays comfortable"}
      ]},
    "tue": {"type": "train", "title": "KB 16kg · 3×10–12", "sub": "Intervals up to 9 km/h", "segments": "@mon"},
    "wed": {"type": "train", "title": "KB 16kg · 3×10–12", "sub": "Intervals up to 9 km/h", "segments": "@mon"},
    "thu": {"type": "train", "title": "KB 16kg · 3×10–12", "sub": "Intervals up to 9 km/h", "segments": "@mon"},
    "fri": {"type": "train", "title": "KB 16kg · 3×10–12", "sub": "Intervals up to 9 km/h", "segments": "@mon"},
    "sat": {"type": "light", "title": "Walk / mobility", "sub": "30–35 min easy", "weeks": [4, 7]},
    "sun": {"type": "rest", "title": "Rest day", "sub": ""}
  }},
  {"phase": 3, "label": "Push", "weeks": [9, 12], "weekday_rules": {
    "mon": {"type": "train", "title": "KB 16–20kg · 4×10–12", "sub": "Intervals up to 10 km/h",
      "segments": [
        {"k": "Warm-up", "v": "5 min treadmill walk at 4.5 km/h"},
        {"k": "Kettlebell", "v": "16kg, or 20kg if that progression feels solid · 4 sets × 10–12"},
        {"k": "Intervals", "v": "3 cycles, top speed 10 km/h: 5 @4.5 / 5 @6.5 / 5 @10 / 5 @4.5"},
        {"k": "Core", "v": "2–3 × 30 sec front plank hold"}
      ]},
    "tue": {"type": "train", "title": "KB 16–20kg · 4×10–12", "sub": "Intervals up to 10 km/h", "segments": "@mon"},
    "wed": {"type": "train", "title": "KB 16–20kg · 4×10–12", "sub": "Intervals up to 10 km/h", "segments": "@mon"},
    "thu": {"type": "train", "title": "KB 16–20kg · 4×10–12", "sub": "Intervals up to 10 km/h", "segments": "@mon"},
    "fri": {"type": "train", "title": "KB 16–20kg · 4×10–12", "sub": "Intervals up to 10 km/h", "segments": "@mon"},
    "sat": {"type": "light", "title": "KB mobility", "sub": "Optional — halos, light goblet holds", "weeks": [8, 12]},
    "sun": {"type": "rest", "title": "Rest day", "sub": ""}
  }}
]'::jsonb, 'Twelve weeks done'),

('martina', '2026-08-03', '2026-10-23', '[
  {"phase": 1, "label": "Foundation", "weeks": [1, 4], "weekday_rules": {
    "mon": {"type": "train", "title": "Bands + 4kg KB", "sub": "Cardio 20–30 min",
      "segments": [
        {"k": "Cardio", "v": "20–30 min easy treadmill walk or steady bike — from week 3, add 2–3 short faster intervals"},
        {"k": "Strength", "v": "Band squats, band rows, 4kg KB deadlift, wall or knee push-ups, step-ups · 2–3 sets × 10–12"}
      ]},
    "tue": {"type": "rest", "title": "Rest day", "sub": ""},
    "wed": {"type": "train", "title": "Bands + 4kg KB", "sub": "Cardio 20–30 min", "segments": "@mon"},
    "thu": {"type": "rest", "title": "Rest day", "sub": ""},
    "fri": {"type": "train", "title": "Bands + 4kg KB", "sub": "Cardio 20–30 min", "segments": "@mon"},
    "sat": {"type": "light", "title": "Light walk or bike", "sub": "no strength work", "weeks": [1, 3]},
    "sun": {"type": "rest", "title": "Rest day", "sub": ""}
  }},
  {"phase": 2, "label": "Build", "weeks": [5, 8], "weekday_rules": {
    "mon": {"type": "train", "title": "4kg KB swings", "sub": "Cardio 30–35 min",
      "segments": [
        {"k": "Cardio", "v": "30–35 min with intervals: 3 cycles of 4 min easy / 2 min moderate"},
        {"k": "Strength", "v": "Same circuit · 3 sets × 10–12. Add 4kg KB swings once the hip hinge feels comfortable"}
      ]},
    "tue": {"type": "rest", "title": "Rest day", "sub": ""},
    "wed": {"type": "train", "title": "4kg KB swings", "sub": "Cardio 30–35 min", "segments": "@mon"},
    "thu": {"type": "rest", "title": "Rest day", "sub": ""},
    "fri": {"type": "train", "title": "4kg KB swings", "sub": "Cardio 30–35 min", "segments": "@mon"},
    "sat": {"type": "light", "title": "Cardio + light bands", "sub": "25–30 min", "weeks": [4, 7]},
    "sun": {"type": "rest", "title": "Rest day", "sub": ""}
  }},
  {"phase": 3, "label": "Progress", "weeks": [9, 12], "weekday_rules": {
    "mon": {"type": "train", "title": "12kg KB lifts", "sub": "Cardio 35–40 min",
      "segments": [
        {"k": "Cardio", "v": "35–40 min intervals: 5 min easy / 5 moderate / 5 harder / 5 easy, repeated"},
        {"k": "Strength", "v": "Deadlift and goblet squat move to 12kg once 4kg feels easy; keep push-ups and rows · 3–4 sets × 10–12"}
      ]},
    "tue": {"type": "rest", "title": "Rest day", "sub": ""},
    "wed": {"type": "train", "title": "12kg KB lifts", "sub": "Cardio 35–40 min", "segments": "@mon"},
    "thu": {"type": "rest", "title": "Rest day", "sub": ""},
    "fri": {"type": "train", "title": "12kg KB lifts", "sub": "Cardio 35–40 min", "segments": "@mon"},
    "sat": {"type": "light", "title": "4th session", "sub": "Full circuit or longer cardio", "weeks": [8, 12]},
    "sun": {"type": "rest", "title": "Rest day", "sub": ""}
  }}
]'::jsonb, 'Twelve weeks done');
