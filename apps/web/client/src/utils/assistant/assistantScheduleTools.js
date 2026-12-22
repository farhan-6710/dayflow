import { format } from "date-fns";

import { WORKSPACE_DASHBOARD_PATH } from "@/constants/routes/workspaceRoutes";
import { fetchTodos } from "@/services/dashboard/todosService";
import { fetchTasks } from "@/services/tasks/tasksService";
import {
  calendarLink,
  describeTask,
  MAX_RESULTS,
  matchesQuery,
  textArg,
} from "@/utils/assistant/assistantToolHelpers";
import { parseDateValue, serializeDateValue } from "@/utils/shared/dateValue";
import { isTaskOpen, isTaskOverdue } from "@/utils/tasks/openTasks";

// "open" and "overdue" are worked out, as on the dashboard. The others are the saved status
function hasStatus(task, status) {
  if (!status) return true;
  if (status === "open") return isTaskOpen(task);
  if (status === "overdue") return isTaskOverdue(task, serializeDateValue(new Date()));
  return task.status === status;
}

export const getTasks = async (args) => {
  const status = textArg(args, "status");
  const from = textArg(args, "from");
  const to = textArg(args, "to");
  const query = textArg(args, "query");
  const tasks = (await fetchTasks())
    .filter((task) => hasStatus(task, status))
    .filter((task) => (!from || (task.due_date ?? "") >= from) && (!to || (task.due_date ?? "9999") <= to))
    .filter((task) => matchesQuery(task.title, query))
    .sort((a, b) => (a.due_date ?? "9999").localeCompare(b.due_date ?? "9999"));
  return { tasks: tasks.slice(0, MAX_RESULTS).map(describeTask), total: tasks.length };
};

export const getSchedule = async (args) => {
  const day = parseDateValue(textArg(args, "date")) ?? new Date();
  const date = serializeDateValue(day);
  const tasks = await fetchTasks();
  return {
    date,
    weekday: format(day, "EEEE"),
    calendar_link: calendarLink(date),
    tasks_due: tasks.filter((task) => task.due_date === date).map(describeTask),
    overdue_open_tasks: tasks.filter((task) => isTaskOverdue(task, date)).length,
  };
};

export const getTodos = async (args) => {
  const status = textArg(args, "status");
  const todos = (await fetchTodos()).filter((todo) => !status || todo.status === status);
  return {
    todos: todos.slice(0, MAX_RESULTS).map((todo) => ({ title: todo.title, status: todo.status })),
    total: todos.length,
    link: WORKSPACE_DASHBOARD_PATH,
  };
};
