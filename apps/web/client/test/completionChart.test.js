import { expect, test } from "vitest";

import { buildCompletionChart } from "@/utils/dashboard/completionChart";

const done = (updated_at) => ({ status: "done", updated_at });

test("counts completed tasks per day for both months", () => {
  const tasks = [done("2026-03-01T09:00"), done("2026-03-01T23:59"), done("2026-02-28T09:00"), { status: "todo", updated_at: "2026-03-01T09:00" }];
  const chart = buildCompletionChart(tasks, "2026-03", "2026-02");

  expect(chart.points[0]).toEqual({ day: "1", primary: 2, compare: 0 });
  expect(chart.points[27]).toEqual({ day: "28", primary: 0, compare: 1 });
  expect(chart.growthPercent).toBe(100);
});

test("is as long as the longer month", () => {
  expect(buildCompletionChart([], "2026-02", "2026-03").points).toHaveLength(31);
});

test("growth needs something to compare with", () => {
  expect(buildCompletionChart([], "2026-03", "2026-02").growthPercent).toBeNull();
  expect(buildCompletionChart([done("2026-03-01T09:00")], "2026-03", "2026-02").growthPercent).toBe(100);
  expect(buildCompletionChart([done("2026-02-01T09:00")], "2026-03", "2026-02").growthPercent).toBe(-100);
});
