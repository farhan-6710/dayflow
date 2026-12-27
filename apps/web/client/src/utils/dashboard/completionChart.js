import { format, getDaysInMonth } from "date-fns";

// Change in percent, or null when there is nothing to compare with
function getGrowthPercent(primaryTotal, compareTotal) {
  if (compareTotal > 0) {
    return ((primaryTotal - compareTotal) / compareTotal) * 100;
  }
  return primaryTotal > 0 ? 100 : null;
}

// Completed tasks per day for two months, such as "2026-12" and "2026-11", with their totals
// days: only those with completed tasks, such as { date: "2026-12-18", completed_tasks: 3 }
export function buildCompletionChart(days, primaryMonth, compareMonth) {
  const primaryDate = new Date(`${primaryMonth}-01T00:00`);
  const compareDate = new Date(`${compareMonth}-01T00:00`);

  // How many tasks were completed on a day. A day that is not in the list has none
  const countOn = (date) => days.find((day) => day.date === date)?.completed_tasks ?? 0;

  // As many days as the longer of the two months
  const dayCount = Math.max(getDaysInMonth(primaryDate), getDaysInMonth(compareDate));
  const points = Array.from({ length: dayCount }, (_, index) => {
    const day = String(index + 1).padStart(2, "0");
    return {
      day: String(index + 1),
      primary: countOn(`${primaryMonth}-${day}`),
      compare: countOn(`${compareMonth}-${day}`),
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
