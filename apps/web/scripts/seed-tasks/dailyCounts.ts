/** How many tasks each day gets, and their statuses, so the dashboard charts look lived-in. */

export const MIN_TASKS_PER_DAY = 2;
export const MAX_TASKS_PER_DAY = 8;

export function shuffle<T>(items: readonly T[]): T[] {
  const copy = [...items];
  for (let i = copy.length - 1; i > 0; i -= 1) {
    const j = Math.floor(Math.random() * (i + 1));
    [copy[i], copy[j]] = [copy[j]!, copy[i]!];
  }
  return copy;
}

export function randomInt(min: number, max: number): number {
  return min + Math.floor(Math.random() * (max - min + 1));
}

export type SeedStatus = "done" | "in_progress" | "missed";

/** ~85–90% done; the rest split between missed and in_progress for demo charts. */
export function statusesForCount(count: number): SeedStatus[] {
  if (count <= 0) return [];
  const doneRatio = 0.85 + Math.random() * 0.05;
  let done = Math.round(count * doneRatio);
  done = Math.min(count, Math.max(0, done));
  const rest = count - done;
  let missed = Math.floor(rest / 2);
  let inProgress = rest - missed;
  if (rest >= 2 && (missed === 0 || inProgress === 0)) {
    missed = 1;
    inProgress = rest - 1;
  }
  return shuffle([
    ...Array.from({ length: done }, () => "done" as const),
    ...Array.from({ length: missed }, () => "missed" as const),
    ...Array.from({ length: inProgress }, () => "in_progress" as const),
  ]);
}

export function dayBounds(year: number, month: number, day: number): { min: number; max: number } {
  const weekday = new Date(year, month - 1, day).getDay();
  const weekend = weekday === 0 || weekday === 6;
  return weekend
    ? { min: MIN_TASKS_PER_DAY, max: 5 }
    : { min: 3, max: MAX_TASKS_PER_DAY };
}

/** Random 2–8 per day, weekends quieter, no flat runs, enough range for the chart. */
export function countsForMonth(year: number, month: number, days: number): number[] {
  const counts: number[] = [];
  for (let day = 1; day <= days; day += 1) {
    const { min, max } = dayBounds(year, month, day);
    let count = randomInt(min, max);
    const previous = counts.at(-1);
    if (previous === count) count = count >= max ? count - 1 : count + 1;
    if (counts.at(-2) === previous && previous === count) {
      count = Math.min(max, Math.max(min, count + 2));
    }
    counts.push(Math.min(max, Math.max(min, count)));
  }
  if (Math.max(...counts) - Math.min(...counts) < 4) {
    counts[Math.max(0, Math.floor(days / 3) - 1)] = MAX_TASKS_PER_DAY;
    counts[Math.min(days - 1, Math.floor((2 * days) / 3))] = MIN_TASKS_PER_DAY;
  }
  return counts;
}
