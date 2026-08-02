const planEngine = require('../src/plan-engine.js');
const blocks = require('./test-blocks.json');

// ---- Original hard-coded logic, copied verbatim from the shipped DC source ----
const DAY = 86400000;
const START = new Date(2026, 7, 3).getTime();
const FIRST = new Date(2026, 7, 1).getTime();
const LAST = new Date(2026, 9, 23).getTime();

function weekNumOrig(d) { return Math.floor((d.getTime() - START) / (DAY * 7)) + 1; }
function phaseOfOrig(w) { return w <= 4 ? 1 : w <= 8 ? 2 : 3; }

function dayInfoOrig(person, d) {
  const t = d.getTime();
  if (t < FIRST || t > new Date(2026, 9, 25).getTime()) return null;
  if (t > LAST) return { type: 'rest', title: 'Plan complete', sub: 'Twelve weeks done' };
  const dow = d.getDay();
  const w = Math.max(1, weekNumOrig(d)), p = phaseOfOrig(w);
  if (dow === 0) return { type: 'rest', title: 'Rest day', sub: '' };
  if (person === 'chris') {
    if (dow === 6) {
      if (w <= 3) return { type: 'light', title: 'Easy walk', sub: '20–30 min, no kettlebell' };
      if (w <= 7) return { type: 'light', title: 'Walk / mobility', sub: '30–35 min easy' };
      return { type: 'light', title: 'KB mobility', sub: 'Optional — halos, light goblet holds' };
    }
    if (p === 1) return { type: 'train', title: 'KB 12kg · 3×10–12', sub: 'Intervals 4.5 / 6 / 8 km/h' };
    if (p === 2) return { type: 'train', title: 'KB 16kg · 3×10–12', sub: 'Intervals up to 9 km/h' };
    return { type: 'train', title: 'KB 16–20kg · 4×10–12', sub: 'Intervals up to 10 km/h' };
  }
  if (dow === 6) {
    if (w <= 3) return { type: 'light', title: 'Light walk or bike', sub: 'no strength work' };
    if (w <= 7) return { type: 'light', title: 'Cardio + light bands', sub: '25–30 min' };
    return { type: 'light', title: '4th session', sub: 'Full circuit or longer cardio' };
  }
  if (dow === 2 || dow === 4) return { type: 'rest', title: 'Rest day', sub: '' };
  if (p === 1) return { type: 'train', title: 'Bands + 4kg KB', sub: 'Cardio 20–30 min' };
  if (p === 2) return { type: 'train', title: '4kg KB swings', sub: 'Cardio 30–35 min' };
  return { type: 'train', title: '12kg KB lifts', sub: 'Cardio 35–40 min' };
}

function segsForOrig(person, info, w) {
  if (!info) return [];
  const p = phaseOfOrig(Math.min(12, Math.max(1, w)));
  if (info.type === 'rest') return [{ k: 'Recovery', v: 'No training today. Hydrate, eat well, sleep well — recovery is when the work pays off.' }];
  if (info.type === 'light') return [{ k: 'Session', v: info.title + (info.sub ? ' — ' + info.sub : '') + '. Keep it relaxed; this day is optional.' }];
  if (person === 'chris') {
    const segs = [{ k: 'Warm-up', v: '5 min treadmill walk at 4.5 km/h' }];
    if (p === 1) {
      segs.push({ k: 'Kettlebell', v: '12kg — sumo deadlift, box goblet squat, seated halo · 3 sets × 10–12 reps' });
      segs.push({ k: 'Intervals', v: '3 cycles: 5 min @4.5 / 5 @6 / 5 @8 / 5 @4.5 km/h' });
    } else if (p === 2) {
      segs.push({ k: 'Kettlebell', v: 'Move to 16kg once 12kg ×3×12 feels easy. Same three exercises · 3 sets × 10–12' });
      segs.push({ k: 'Intervals', v: '3 cycles, top speed 9 km/h: 5 @4.5 / 5 @6 / 5 @9 / 5 @4.5' });
      segs.push({ k: 'Core', v: 'Optional 2 × 20–30 sec front plank — only if your back stays comfortable' });
    } else {
      segs.push({ k: 'Kettlebell', v: '16kg, or 20kg if that progression feels solid · 4 sets × 10–12' });
      segs.push({ k: 'Intervals', v: '3 cycles, top speed 10 km/h: 5 @4.5 / 5 @6.5 / 5 @10 / 5 @4.5' });
      segs.push({ k: 'Core', v: '2–3 × 30 sec front plank hold' });
    }
    return segs;
  }
  if (p === 1) return [
    { k: 'Cardio', v: '20–30 min easy treadmill walk or steady bike — from week 3, add 2–3 short faster intervals' },
    { k: 'Strength', v: 'Band squats, band rows, 4kg KB deadlift, wall or knee push-ups, step-ups · 2–3 sets × 10–12' }];
  if (p === 2) return [
    { k: 'Cardio', v: '30–35 min with intervals: 3 cycles of 4 min easy / 2 min moderate' },
    { k: 'Strength', v: 'Same circuit · 3 sets × 10–12. Add 4kg KB swings once the hip hinge feels comfortable' }];
  return [
    { k: 'Cardio', v: '35–40 min intervals: 5 min easy / 5 moderate / 5 harder / 5 easy, repeated' },
    { k: 'Strength', v: 'Deadlift and goblet squat move to 12kg once 4kg feels easy; keep push-ups and rows · 3–4 sets × 10–12' }];
}
// ---- end original logic ----

let pass = 0, fail = 0;
const people = ['chris', 'martina'];
const sweepStart = new Date(2026, 6, 28).getTime();
const sweepEnd = new Date(2026, 10, 2).getTime();

for (const person of people) {
  const block = blocks[person];
  for (let t = sweepStart; t <= sweepEnd; t += DAY) {
    const d = new Date(t);
    const expected = dayInfoOrig(person, d);
    const actual = planEngine.dayInfo(block, d);

    const norm = x => x ? JSON.stringify({ type: x.type, title: x.title, sub: x.sub || '' }) : 'null';
    if (norm(expected) !== norm(actual)) {
      fail++;
      console.log('DAYINFO MISMATCH', person, d.toDateString(),
        '\n  expected:', norm(expected),
        '\n  actual:  ', norm(actual));
    } else {
      pass++;
    }

    // segsFor uses the ORIGINAL global week number as its 3rd arg at every call
    // site in the DC source (this pass deliberately doesn't touch weekNum call
    // sites) -- verify planEngine.segsFor against that same w.
    const w = Math.max(1, weekNumOrig(d));
    const expectedSegs = segsForOrig(person, expected, w);
    const actualSegs = planEngine.segsFor(block, w, actual);
    const normSegs = x => JSON.stringify(x);
    if (normSegs(expectedSegs) !== normSegs(actualSegs)) {
      fail++;
      console.log('SEGSFOR MISMATCH', person, d.toDateString(),
        '\n  expected:', normSegs(expectedSegs),
        '\n  actual:  ', normSegs(actualSegs));
    } else {
      pass++;
    }
  }
}

console.log(`\n${pass} matched, ${fail} mismatched`);
process.exit(fail ? 1 : 0);
