import { afterEach, beforeEach, expect, test, vi } from "vitest";

import { fetchTasks } from "@/services/tasks/tasksService";
import { trimHistory } from "@/utils/assistant/assistantSession";
import { answerToolCalls } from "@/utils/assistant/assistantTools";

vi.mock("@/services/tasks/tasksService");

const tasks = [
  { title: "Someday", status: "todo", due_date: null },
  { title: "Late", status: "todo", due_date: "2026-12-20" },
  { title: "Marked overdue", status: "overdue", due_date: "2026-12-21" },
  { title: "Finished", status: "done", due_date: "2026-12-20" },
  { title: "Today", status: "in_progress", due_date: "2026-12-22" },
];

// What Flowy gets back for one tool call
async function answerOf(name, args) {
  const { parts } = await answerToolCalls([{ functionCall: { id: "1", name, args } }]);
  return parts[0].functionResponse.response;
}

const titlesOf = async (args) => (await answerOf("get_tasks", args)).tasks.map((task) => task.title);

beforeEach(() => {
  vi.useFakeTimers();
  vi.setSystemTime(new Date(2026, 11, 22, 10));
  vi.mocked(fetchTasks).mockResolvedValue(tasks);
});
afterEach(() => vi.useRealTimers());

test("overdue is every late task that is not done", async () => {
  expect(await titlesOf({ status: "overdue" })).toEqual(["Late", "Marked overdue"]);
});

test("open leaves out only what is done, without a date last", async () => {
  expect(await titlesOf({ status: "open" })).toEqual(["Late", "Marked overdue", "Today", "Someday"]);
});

test("a date range leaves out tasks without a date", async () => {
  expect(await titlesOf({ from: "2026-12-21", to: "2026-12-22" })).toEqual(["Marked overdue", "Today"]);
});

test("the schedule counts the same overdue tasks", async () => {
  expect(await answerOf("get_schedule")).toMatchObject({ date: "2026-12-22", overdue_open_tasks: 2 });
});

test("a failure becomes an answer, so the chat goes on", async () => {
  vi.mocked(fetchTasks).mockRejectedValue(new Error("Server is down."));

  expect(await answerOf("get_tasks")).toEqual({ error: "Server is down." });
  expect(await answerOf("make_coffee")).toEqual({ error: "Unknown tool make_coffee." });
});

test("a long chat is cut at a question, never inside a tool call", () => {
  const question = { role: "user", parts: [{ text: "Hi" }] };
  const toolAnswer = { role: "user", parts: [{ functionResponse: {} }] };
  const reply = { role: "model", parts: [{ text: "Hello" }] };
  const history = [question, reply, toolAnswer, reply, question, ...Array(28).fill(reply)];

  expect(trimHistory(history)).toEqual([question, ...Array(28).fill(reply)]);
});
