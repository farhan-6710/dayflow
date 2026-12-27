import { afterEach, beforeEach, expect, test, vi } from "vitest";

import { formatDateFilterLabel, getDateFilterDays } from "@/utils/shared/dateFilters";

const period = (id) => ({ mode: "period", period: id });

beforeEach(() => {
  vi.useFakeTimers();
  vi.setSystemTime(new Date(2026, 0, 15, 10));
});
afterEach(() => vi.useRealTimers());

test("All has no first or last day", () => {
  expect(getDateFilterDays({ mode: "all" })).toEqual({});
});

test("This Month ends today", () => {
  expect(getDateFilterDays(period("this_month"))).toEqual({ from: "2026-01-01", to: "2026-01-15" });
});

test("Last Month in January is December of the year before", () => {
  expect(getDateFilterDays(period("last_month"))).toEqual({ from: "2025-12-01", to: "2025-12-31" });
});

test("Last 3 Months is this month and the two before", () => {
  expect(getDateFilterDays(period("last_3_months"))).toEqual({ from: "2025-11-01", to: "2026-01-15" });
});

test("a custom range includes its whole last day", () => {
  const range = { mode: "range", from: new Date(2026, 0, 4), to: new Date(2026, 0, 6) };

  expect(getDateFilterDays(range)).toEqual({ from: "2026-01-04", to: "2026-01-06" });
});

test("a range of one day shows one date", () => {
  const day = new Date(2026, 0, 4);

  expect(formatDateFilterLabel({ mode: "range", from: day, to: day })).toBe("Jan 4, 2026");
});
