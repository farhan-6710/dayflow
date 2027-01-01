import { format, subDays } from "date-fns";

import { WORKSPACE_DASHBOARD_PATH } from "@/constants/routes/workspaceRoutes";
import { fetchTodos } from "@/services/dashboard/todosService";
import { fetchTasksByDates, searchTasks } from "@/services/tasks/tasksService";
import {
  calendarLink,
  describeTask,
  MAX_RESULTS,
  textArg,
} from "@/utils/assistant/assistantToolAnswers";
import { parseDateValue, serializeDateValue } from "@/utils/shared/dateValue";

// "open" and "overdue" are worked out by the server, as on the dashboard. The others are the saved status
export const getTasks = async (args) => {
  const { tasks, total_tasks } = await searchTasks({
    status: textArg(args, "status"),
    from: textArg(args, "from"),
    to: textArg(args, "to"),
    query: textArg(args, "query"),
  });
  return { tasks: tasks.map(describeTask), total: total_tasks };
};

export const getSchedule = async (args) => {
  const day = parseDateValue(textArg(args, "date")) ?? new Date();
  const date = serializeDateValue(day);
  const dayBefore = serializeDateValue(subDays(day, 1));
  const [tasksDue, overdue] = await Promise.all([
    fetchTasksByDates(date, date),
    // Overdue on that day, which can be another day than today
    searchTasks({ status: "open", to: dayBefore }),
  ]);
  return {
    date,
    weekday: format(day, "EEEE"),
    calendar_link: calendarLink(date),
    tasks_due: tasksDue.map(describeTask),
    overdue_open_tasks: overdue.total_tasks,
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
