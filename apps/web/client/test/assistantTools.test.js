import { afterEach, beforeEach, expect, test, vi } from "vitest";

import { fetchTasksByDates, searchTasks } from "@/services/tasks/tasksService";
import { trimHistory } from "@/utils/assistant/assistantSession";
import { answerToolCalls } from "@/utils/assistant/assistantTools";

vi.mock("@/services/tasks/tasksService");

// What Flowy gets back for one tool call
async function answerOf(name, args) {
  const { parts } = await answerToolCalls([{ functionCall: { id: "1", name, args } }]);
  return parts[0].functionResponse.response;
}

beforeEach(() => {
  vi.useFakeTimers();
  vi.setSystemTime(new Date(2026, 11, 22, 10));
  vi.mocked(searchTasks).mockResolvedValue({ tasks: [{ title: "Late", status: "todo", due_date: "2026-12-20" }], total_tasks: 12 });
  vi.mocked(fetchTasksByDates).mockResolvedValue([]);
});
afterEach(() => vi.useRealTimers());

test("a task search says how many there are in all", async () => {
  const answer = await answerOf("get_tasks", { status: "overdue" });

  expect(searchTasks).toHaveBeenCalledWith(expect.objectContaining({ status: "overdue" }));
  expect(answer).toMatchObject({ tasks: [{ title: "Late", link: "/workspace/my-calendar?date=2026-12-20" }], total: 12 });
});

test("the schedule of another day measures overdue from that day", async () => {
  const answer = await answerOf("get_schedule", { date: "2026-12-30" });

  expect(fetchTasksByDates).toHaveBeenCalledWith("2026-12-30", "2026-12-30");
  expect(searchTasks).toHaveBeenCalledWith({ status: "open", to: "2026-12-29" });
  expect(answer).toMatchObject({ date: "2026-12-30", overdue_open_tasks: 12 });
});

test("a failure becomes an answer, so the chat goes on", async () => {
  vi.mocked(searchTasks).mockRejectedValue(new Error("Server is down."));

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
