/** How many tasks each day gets, and their statuses, so the dashboard charts look lived-in. */

const WEEKDAY_TASKS = { min: 3, max: 8 };
const WEEKEND_TASKS = { min: 2, max: 5 };
const DONE_CHANCE = 0.87;

export function shuffle(items) {
  const copy = [...items];
  for (let i = copy.length - 1; i > 0; i -= 1) {
    const j = Math.floor(Math.random() * (i + 1));
    [copy[i], copy[j]] = [copy[j], copy[i]];
  }
  return copy;
}

/** A random number of tasks for one day. Weekends are quieter. */
export function getTaskCount(year, month, day) {
  const weekday = new Date(year, month - 1, day).getDay();
  const { min, max } = weekday === 0 || weekday === 6 ? WEEKEND_TASKS : WEEKDAY_TASKS;
  return min + Math.floor(Math.random() * (max - min + 1));
}

/** Mostly done. The rest is overdue or in progress. */
export function getRandomStatus() {
  if (Math.random() < DONE_CHANCE) return "done";
  return Math.random() < 0.5 ? "overdue" : "in_progress";
}
