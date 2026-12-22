import { describe, expect, test } from "vitest";

import { formatTimeRange, itemsWithoutTime, positionItems } from "@/utils/my-calendar/calendarTimeline";

const at = (time) => ({ time });

// The columns as "left/width" in percent
const columnsOf = (...times) =>
  positionItems(times.map(at)).map(({ leftPercent, widthPercent }) => `${leftPercent}/${widthPercent}`);

describe("formatTimeRange", () => {
  test.each([
    ["10:00 AM", "10:00 AM – 11:00 AM"],
    ["11:30 AM", "11:30 AM – 12:30 PM"],
    ["11:30 PM", "11:30 PM – 12:30 AM"],
  ])("%s lasts an hour", (time, range) => {
    expect(formatTimeRange(time)).toBe(range);
  });

  test("no time gives no range", () => {
    expect(formatTimeRange(null)).toBeNull();
  });
});

describe("positionItems", () => {
  test("tasks at the same time share the width", () => {
    expect(columnsOf("9:00 AM", "9:00 AM")).toEqual(["0/50", "50/50"]);
  });

  test("a task that starts when another ends gets the full width", () => {
    expect(columnsOf("9:00 AM", "10:00 AM")).toEqual(["0/100", "0/100"]);
  });

  test("a task takes the first column that is free again", () => {
    expect(columnsOf("9:00 AM", "9:30 AM", "10:00 AM")).toEqual(["0/50", "50/50", "0/50"]);
  });

  test("every task is either on the timeline or above it", () => {
    const items = [at("6:00 AM"), at("12:00 AM"), at("11:00 PM"), at(null), at("soon")];

    expect(positionItems(items).map(({ item }) => item.time)).toEqual(["6:00 AM"]);
    expect(itemsWithoutTime(items).map(({ time }) => time)).toEqual(["12:00 AM", "11:00 PM", null, "soon"]);
  });
});
