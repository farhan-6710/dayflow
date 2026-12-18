import { format } from "date-fns";

import { WORKSPACE_DAILY_REMINDERS_PATH, WORKSPACE_DASHBOARD_PATH } from "@/constants/routes/workspaceRoutes";
import { fetchTodos } from "@/services/dashboard/todosService";
import { fetchReminders } from "@/services/reminders/remindersService";
import { fetchTasks } from "@/services/tasks/tasksService";
import type { ReminderDayKey } from "@/types/reminders/reminder";
import {
  calendarLink,
  describeTask,
  MAX_RESULTS,
  matchesQuery,
  textArg,
  type AssistantTool,
} from "@/utils/assistant/assistantToolHelpers";
import { parseDateValue, serializeDateValue } from "@/utils/shared/dateValue";

const OPEN_STATUSES = new Set(["todo", "in_progress"]);
const WEEKDAY_KEYS: ReminderDayKey[] = ["sun", "mon", "tue", "wed", "thu", "fri", "sat"];

export const getTasks: AssistantTool = async (userId, args) => {
  const status = textArg(args, "status");
  const from = textArg(args, "from");
  const to = textArg(args, "to");
  const query = textArg(args, "query");
  const tasks = (await fetchTasks(userId))
    .filter((task) => (status === "open" ? OPEN_STATUSES.has(task.status) : !status || task.status === status))
    .filter((task) => (!from || (task.due_date ?? "") >= from) && (!to || (task.due_date ?? "9999") <= to))
    .filter((task) => matchesQuery(task.title, query))
    .sort((a, b) => (a.due_date ?? "9999").localeCompare(b.due_date ?? "9999"));
  return { tasks: tasks.slice(0, MAX_RESULTS).map(describeTask), total: tasks.length };
};

export const getSchedule: AssistantTool = async (userId, args) => {
  const day = parseDateValue(textArg(args, "date")) ?? new Date();
  const date = serializeDateValue(day);
  const [tasks, reminders] = await Promise.all([fetchTasks(userId), fetchReminders(userId)]);
  const weekday = WEEKDAY_KEYS[day.getDay()];
  return {
    date,
    weekday: format(day, "EEEE"),
    calendar_link: calendarLink(date),
    tasks_due: tasks.filter((task) => task.due_date === date).map(describeTask),
    overdue_open_tasks: tasks.filter((task) => task.due_date && task.due_date < date && OPEN_STATUSES.has(task.status)).length,
    reminders: reminders
      .filter((reminder) => !reminder.is_disabled && reminder.days_of_week.includes(weekday))
      .map((reminder) => ({ title: reminder.title, time: reminder.reminder_time })),
    reminders_link: WORKSPACE_DAILY_REMINDERS_PATH,
  };
};

export const getTodos: AssistantTool = async (userId, args) => {
  const status = textArg(args, "status");
  const todos = (await fetchTodos(userId)).filter((todo) => !status || todo.status === status);
  return {
    todos: todos.slice(0, MAX_RESULTS).map((todo) => ({ title: todo.title, status: todo.status })),
    total: todos.length,
    link: WORKSPACE_DASHBOARD_PATH,
  };
};
