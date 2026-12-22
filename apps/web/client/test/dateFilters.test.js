import { afterEach, beforeEach, expect, test, vi } from "vitest";

import { formatDateFilterLabel, isInDateFilter } from "@/utils/shared/dateFilters";

const period = (id) => ({ mode: "period", period: id });

beforeEach(() => {
  vi.useFakeTimers();
  vi.setSystemTime(new Date(2026, 0, 15, 10));
});
afterEach(() => vi.useRealTimers());

test("All keeps everything", () => {
  expect(isInDateFilter("2001-01-01T00:00", { mode: "all" })).toBe(true);
});

test("Last Month in January is December of the year before", () => {
  expect(isInDateFilter("2025-12-01T00:00", period("last_month"))).toBe(true);
  expect(isInDateFilter("2025-12-31T23:59", period("last_month"))).toBe(true);
  expect(isInDateFilter("2026-01-01T00:00", period("last_month"))).toBe(false);
});

test("Last 3 Months is this month and the two before", () => {
  expect(isInDateFilter("2025-11-01T00:00", period("last_3_months"))).toBe(true);
  expect(isInDateFilter("2025-10-31T23:59", period("last_3_months"))).toBe(false);
});

test("a custom range includes its whole last day", () => {
  const range = { mode: "range", from: new Date(2026, 0, 4), to: new Date(2026, 0, 6) };

  expect(isInDateFilter("2026-01-04T00:00", range)).toBe(true);
  expect(isInDateFilter("2026-01-06T23:59", range)).toBe(true);
  expect(isInDateFilter("2026-01-07T00:00", range)).toBe(false);
});

test("a range of one day shows one date", () => {
  const day = new Date(2026, 0, 4);

  expect(formatDateFilterLabel({ mode: "range", from: day, to: day })).toBe("Jan 4, 2026");
});
