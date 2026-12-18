import { endOfWeek, format, isWithinInterval, startOfWeek, subWeeks } from "date-fns";

import { parseDateValue } from "@/utils/shared/dateValue";

// The weekday name that appears most often, or null for an empty list
function getMostCommon(weekdays) {
  const counts = new Map();
  for (const weekday of weekdays) {
    counts.set(weekday, (counts.get(weekday) ?? 0) + 1);
  }
  const [busiest] = [...counts.entries()].sort((a, b) => b[1] - a[1]);
  return busiest ? busiest[0] : null;
}

// This week's numbers, Monday to Sunday
export function getWeeklyInsights(tasks) {
  const now = new Date();
  const thisWeek = { start: startOfWeek(now, { weekStartsOn: 1 }), end: endOfWeek(now, { weekStartsOn: 1 }) };
  const lastWeek = { start: subWeeks(thisWeek.start, 1), end: subWeeks(thisWeek.end, 1) };

  const doneTasks = tasks.filter((task) => task.status === "done");

  // Due dates that fall in this week
  const dueDates = tasks
    .map((task) => parseDateValue(task.due_date))
    .filter((date) => date !== undefined)
    .filter((date) => isWithinInterval(date, thisWeek));

  return {
    completedThisWeek: doneTasks.filter((task) => isWithinInterval(new Date(task.updated_at), thisWeek)).length,
    completedLastWeek: doneTasks.filter((task) => isWithinInterval(new Date(task.updated_at), lastWeek)).length,
    dueThisWeek: dueDates.length,
    busiestDay: getMostCommon(dueDates.map((date) => format(date, "EEEE"))),
  };
}
