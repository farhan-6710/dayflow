import { describe, expect, test } from "vitest";

import { isTaskOpen, isTaskOverdue } from "@/utils/tasks/openTasks";

const TODAY = "2026-12-22";
const YESTERDAY = "2026-12-21";

describe("isTaskOpen", () => {
  test.each(["todo", "in_progress", "overdue"])("a task marked %s is open", (status) => {
    expect(isTaskOpen({ status })).toBe(true);
  });

  test("a completed task is not open", () => {
    expect(isTaskOpen({ status: "done" })).toBe(false);
  });
});

describe("isTaskOverdue", () => {
  test.each(["todo", "in_progress", "overdue"])("a late task marked %s is overdue", (status) => {
    expect(isTaskOverdue({ status, due_date: YESTERDAY }, TODAY)).toBe(true);
  });

  test("a completed task is never overdue", () => {
    expect(isTaskOverdue({ status: "done", due_date: YESTERDAY }, TODAY)).toBe(false);
  });

  test("a task due today is not overdue yet", () => {
    expect(isTaskOverdue({ status: "todo", due_date: TODAY }, TODAY)).toBe(false);
  });

  test("a task without a date is not overdue", () => {
    expect(isTaskOverdue({ status: "todo", due_date: null }, TODAY)).toBe(false);
  });
});
