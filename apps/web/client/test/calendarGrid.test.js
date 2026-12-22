import { expect, test } from "vitest";

import { buildMonthDays, formatWeekTitle } from "@/utils/my-calendar/calendarGrid";
import { parseDateValue, serializeDateValue } from "@/utils/shared/dateValue";

test("a month is always six weeks, from Sunday", () => {
  // February 2026 starts on a Sunday and needs only four
  const days = buildMonthDays(new Date(2026, 1, 1)).map(serializeDateValue);

  expect(days).toHaveLength(42);
  expect(days[0]).toBe("2026-02-01");
  expect(days.at(-1)).toBe("2026-03-14");
});

test.each([
  ["one month", new Date(2026, 9, 28), "25 – 31 Oct 2026"],
  ["two months", new Date(2026, 8, 30), "27 Sep – 3 Oct 2026"],
  ["two years", new Date(2026, 11, 31), "27 Dec 2026 – 2 Jan 2027"],
])("the title of a week in %s", (_, day, title) => {
  expect(formatWeekTitle(day)).toBe(title);
});

test.each([null, "", "tomorrow", "2026-02-30"])("%j is not a date", (value) => {
  expect(parseDateValue(value)).toBeUndefined();
});
