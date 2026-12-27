import { expect, test } from "vitest";

import { buildCompletionChart } from "@/utils/dashboard/completionChart";

test("counts completed tasks per day for both months", () => {
  const days = [{ date: "2026-02-28", completed_tasks: 1 }, { date: "2026-03-01", completed_tasks: 2 }];
  const chart = buildCompletionChart(days, "2026-03", "2026-02");

  expect(chart.points[0]).toEqual({ day: "1", primary: 2, compare: 0 });
  expect(chart.points[27]).toEqual({ day: "28", primary: 0, compare: 1 });
  expect(chart.growthPercent).toBe(100);
});

test("is as long as the longer month", () => {
  expect(buildCompletionChart([], "2026-02", "2026-03").points).toHaveLength(31);
});

test("growth needs something to compare with", () => {
  expect(buildCompletionChart([], "2026-03", "2026-02").growthPercent).toBeNull();
  expect(buildCompletionChart([{ date: "2026-03-01", completed_tasks: 1 }], "2026-03", "2026-02").growthPercent).toBe(100);
  expect(buildCompletionChart([{ date: "2026-02-01", completed_tasks: 1 }], "2026-03", "2026-02").growthPercent).toBe(-100);
});
