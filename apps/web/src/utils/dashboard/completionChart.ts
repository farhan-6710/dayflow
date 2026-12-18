import { format, getDaysInMonth } from "date-fns";

import type { TaskCompletionData } from "@/types/dashboard/taskCompletion";
import type { Task } from "@/types/tasks/task";
import { serializeDateValue } from "@/utils/shared/dateValue";

// Change in percent, or null when there is nothing to compare with
function getGrowthPercent(primaryTotal: number, compareTotal: number): number | null {
  if (compareTotal > 0) {
    return ((primaryTotal - compareTotal) / compareTotal) * 100;
  }
  return primaryTotal > 0 ? 100 : null;
}

// Completed tasks per day for two months, such as "2026-12" and "2026-11", with their totals
export function buildCompletionChart(tasks: Task[], primaryMonth: string, compareMonth: string): TaskCompletionData {
  const primaryDate = new Date(`${primaryMonth}-01T00:00`);
  const compareDate = new Date(`${compareMonth}-01T00:00`);

  // The day each task was done. Uses the last-updated date, as the table has no completed-at column
  const completedDates = tasks
    .filter((task) => task.status === "done")
    .map((task) => serializeDateValue(new Date(task.updated_at)));

  // As many days as the longer of the two months
  const dayCount = Math.max(getDaysInMonth(primaryDate), getDaysInMonth(compareDate));
  const points = Array.from({ length: dayCount }, (_, index) => {
    const day = String(index + 1).padStart(2, "0");
    return {
      day: String(index + 1),
      primary: completedDates.filter((date) => date === `${primaryMonth}-${day}`).length,
      compare: completedDates.filter((date) => date === `${compareMonth}-${day}`).length,
    };
  });

  const primaryTotal = points.reduce((sum, point) => sum + point.primary, 0);
  const compareTotal = points.reduce((sum, point) => sum + point.compare, 0);

  return {
    points,
    primaryLabel: format(primaryDate, "MMMM yyyy"),
    compareLabel: format(compareDate, "MMMM yyyy"),
    primaryDays: getDaysInMonth(primaryDate),
    primaryTotal,
    compareTotal,
    growthPercent: getGrowthPercent(primaryTotal, compareTotal),
  };
}
