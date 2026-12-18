import { WORKSPACE_TASKS_CALENDAR_PATH } from "@/constants/routes/workspaceRoutes";

// Each tool the model can call is an async function that gets the model's arguments and returns plain data.

/** Most rows any tool returns; `total` still reports the full count. */
export const MAX_RESULTS = 10;

/** A trimmed string argument, or undefined when missing or blank. */
export function textArg(args, key) {
  const value = args[key];
  return typeof value === "string" && value.trim() ? value.trim() : undefined;
}

/** True when every word of `query` appears in `haystack` (case-insensitive); no query matches all. */
export function matchesQuery(haystack, query) {
  if (!query) return true;
  const lower = haystack.toLowerCase();
  return query
    .toLowerCase()
    .split(/\s+/)
    .filter(Boolean)
    .every((word) => lower.includes(word));
}

export function calendarLink(date) {
  return date ? `${WORKSPACE_TASKS_CALENDAR_PATH}?date=${date}` : WORKSPACE_TASKS_CALENDAR_PATH;
}

/** The fields of a task the model needs, plus a link to its day. */
export function describeTask(task) {
  return {
    title: task.title,
    status: task.status,
    priority: task.priority,
    due: task.due_date ? `${task.due_date}${task.due_time ? ` ${task.due_time}` : ""}` : null,
    link: calendarLink(task.due_date),
  };
}
