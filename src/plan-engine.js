/**
 * plan-engine.js
 *
 * Replaces the hard-coded dayInfo()/segsFor() branches in the DC source with
 * logic that reads from the `plan_blocks` table (see sql/001_plan_blocks.sql).
 *
 * This is a like-for-like migration: given the seeded block, planEngine.dayInfo()
 * and planEngine.segsFor() should return exactly what the current hard-coded
 * dayInfo()/segsFor() return. Verified by test/test-plan-engine.js.
 *
 * INTEGRATION
 * -----------
 * The DC source fetches plan_blocks once per session (alongside plan_entries,
 * in componentDidMount) into state.planBlocks = { chris: {...}, martina: {...} }
 * keyed by person, and replaces:
 *   dayInfo(person, d) { ... hard-coded branches ... }
 *   segsFor(person, info, w) { ... hard-coded branches ... }
 * with:
 *   dayInfo(person, d) { return planEngine.dayInfo(this.state.planBlocks[person], d); }
 *   segsFor(person, info, w) { return planEngine.segsFor(this.state.planBlocks[person], w, info); }
 *
 * calendar month generation, weight-goal pacing, and the isPlan tab's
 * phase-overview cards (buildMonth(), countProgress(), statusFor(),
 * vals.phaseCards/vals.months in renderVals()) are now also block-driven
 * (2026-08-03) -- see monthsForBlock() usage in the DC source. weekNum()/
 * phaseOf() as bare module constants are gone from those call sites; each
 * now derives its own bounds from state.planBlocks[person].
 *
 * phaseCards() below deliberately drops any segment literally named
 * "Warm-up" from the array-based rows -- the DC source's original
 * hand-written phaseCards arrays (now replaced by this function) omitted it
 * as too trivial for a phase-level summary, and this keeps that convention.
 * Everything else in a train day's segments (Kettlebell/Intervals/Core,
 * Cardio/Strength, etc.) still shows. Note the resulting card text is fuller
 * than the old hand-written summaries in a couple of places (this now reuses
 * the same block-sourced wording as the Today tab's segsFor(), rather than a
 * separately hand-trimmed paraphrase) -- an intentional side effect of having
 * one source of truth instead of two hand-maintained copies that could drift.
 */

const DAY_MS = 86400000;
const WEEKDAY_KEYS = ['sun', 'mon', 'tue', 'wed', 'thu', 'fri', 'sat']; // Date#getDay() order

function ymd(d) {
  return d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0');
}

function parseDate(s) {
  // 'YYYY-MM-DD' -> local Date at midnight, matching the app's existing date handling
  const [y, m, d] = s.split('-').map(Number);
  return new Date(y, m - 1, d);
}

/** Week number (1-indexed) within the block, based on the block's own start_date. */
function weekNum(block, d) {
  const start = parseDate(block.start_date);
  return Math.floor((d.getTime() - start.getTime()) / (DAY_MS * 7)) + 1;
}

/** Which phase object applies to a given week number. */
function phaseFor(block, w) {
  const phases = block.phases;
  const clamped = Math.max(1, w);
  return phases.find(p => clamped >= p.weeks[0] && clamped <= p.weeks[1]) || phases[phases.length - 1];
}

/** Which phase's rule for a given weekday applies at week `w`. Each weekday_rule can
 *  optionally carry its own `weeks` range that overrides the phase's own range -- this
 *  is what lets a "light day" (e.g. Saturday) escalate on a different week boundary than
 *  the main weekday progression, which is exactly what the original hard-coded logic did
 *  (Saturday's tier changes a week earlier than Mon-Fri's does: w<=3/w<=7 vs w<=4/w<=8).
 *  Without this override, a phase-driven schema silently "fixes" that quirk and no longer
 *  matches the shipped app -- caught by test-plan-engine.js, which sweeps every day in the
 *  block and diffs against the original functions verbatim. */
function resolveRuleForWeek(block, dayKey, w) {
  for (const phase of block.phases) {
    const rule = phase.weekday_rules[dayKey];
    if (!rule) continue;
    const range = rule.weeks || phase.weeks;
    if (w >= range[0] && w <= range[1]) {
      if (typeof rule.segments === 'string' && rule.segments.startsWith('@')) {
        const ref = phase.weekday_rules[rule.segments.slice(1)];
        return Object.assign({}, rule, { segments: ref ? ref.segments : [] });
      }
      return rule;
    }
  }
  return null;
}

/**
 * Equivalent to the original dayInfo(person, d) but driven by a plan_blocks row
 * instead of hard-coded branches.
 *
 * @param {object} block - the plan_blocks row for this person: {start_date, end_date, phases}
 * @param {Date} d
 * @returns {{type: 'train'|'light'|'rest', title: string, sub: string} | null}
 */
function dayInfo(block, d) {
  if (!block) return null;
  const start = parseDate(block.start_date);
  const end = parseDate(block.end_date);
  const t = d.getTime();
  const dayAfterEnd = end.getTime() + DAY_MS * 2; // mirrors the original's small grace window
  if (t < start.getTime() - DAY_MS * 2 || t > dayAfterEnd) return null;
  if (t > end.getTime()) {
    return { type: 'rest', title: 'Plan complete', sub: block.complete_message || 'Block finished' };
  }

  const w = Math.max(1, weekNum(block, d));
  const dayKey = WEEKDAY_KEYS[d.getDay()];
  const rule = resolveRuleForWeek(block, dayKey, w);
  if (!rule) return { type: 'rest', title: 'Rest day', sub: '' };
  return { type: rule.type, title: rule.title, sub: rule.sub || '' };
}

/**
 * Equivalent to the original segsFor(person, info, w) but driven by plan_blocks.
 *
 * @param {object} block
 * @param {number} w - week number (as returned alongside dayInfo's caller context)
 * @param {object} info - the dayInfo() result for the same day
 * @returns {Array<{k: string, v: string}>}
 */
function segsFor(block, w, info) {
  if (!info) return [];
  if (info.type === 'rest') {
    return [{ k: 'Recovery', v: 'No training today. Hydrate, eat well, sleep well — recovery is when the work pays off.' }];
  }
  if (info.type === 'light') {
    return [{ k: 'Session', v: info.title + (info.sub ? ' — ' + info.sub : '') + '. Keep it relaxed; this day is optional.' }];
  }
  // 'train' day: re-resolve the rule that produced `info` to recover its segments.
  // Kept as a separate lookup (rather than threading the rule through dayInfo's return
  // value) so the two functions stay independently callable, matching how the original
  // dayInfo()/segsFor() pair was used elsewhere in the codebase.
  for (const key of WEEKDAY_KEYS) {
    const rule = resolveRuleForWeek(block, key, Math.max(1, w));
    if (rule && rule.type === 'train' && rule.title === info.title) {
      return Array.isArray(rule.segments) ? rule.segments : [];
    }
  }
  return [];
}

/** Phase overview cards, replacing the hard-coded arrays in vals.isPlan (renderVals()). */
function phaseCards(block) {
  return block.phases.map(p => {
    const rows = [];
    const seen = new Set();
    const midWeek = p.weeks[0]; // representative week for this phase's weekday content
    ['mon', 'sat'].forEach(dayKey => {
      const rule = resolveRuleForWeek(block, dayKey, dayKey === 'sat' ? p.weeks[0] : midWeek);
      if (!rule) return;
      const label = dayKey === 'sat' ? 'Saturday' : (rule.type === 'train' ? 'Session' : 'Weekday');
      if (seen.has(label)) return;
      seen.add(label);
      if (Array.isArray(rule.segments)) {
        rule.segments.filter(seg => seg.k !== 'Warm-up').forEach(seg => rows.push(seg));
      } else {
        rows.push({ k: label, v: rule.title + (rule.sub ? ' — ' + rule.sub : '') });
      }
    });
    return { weeks: 'Weeks ' + p.weeks[0] + '–' + p.weeks[1], title: p.label, rows };
  });
}

/** Total planned training sessions in the block, for the progress bar / countProgress(). */
function countTrainDays(block) {
  const start = parseDate(block.start_date);
  const end = parseDate(block.end_date);
  let total = 0;
  for (let t = start.getTime(); t <= end.getTime(); t += DAY_MS) {
    const info = dayInfo(block, new Date(t));
    if (info && info.type === 'train') total++;
  }
  return total;
}

/** Every calendar month touched by the block's date range, inclusive, as
 *  {year, month} (month 0-indexed, matching Date's convention) -- replaces
 *  a hard-coded 3-month list (Aug/Sep/Oct) so buildMonth()'s caller works for
 *  a block with different, or a different number of, months. */
function monthsForBlock(block) {
  if (!block) return [];
  const start = parseDate(block.start_date), end = parseDate(block.end_date);
  const months = [];
  let y = start.getFullYear(), m = start.getMonth();
  const endY = end.getFullYear(), endM = end.getMonth();
  while (y < endY || (y === endY && m <= endM)) {
    months.push({ year: y, month: m });
    m++; if (m > 11) { m = 0; y++; }
  }
  return months;
}

const planEngine = { ymd, parseDate, weekNum, phaseFor, dayInfo, segsFor, phaseCards, countTrainDays, monthsForBlock };

// Support both a plain <script> include (window.planEngine) and a module import,
// so it drops into the existing DC source without a build step.
if (typeof window !== 'undefined') window.planEngine = planEngine;
if (typeof module !== 'undefined' && module.exports) module.exports = planEngine;
