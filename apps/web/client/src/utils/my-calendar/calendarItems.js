import { TASK_PRIORITY_LABELS } from "@/constants/tasks/taskStatus";

// Client activities use their own statuses. On the calendar they take the colour of the matching task status
const ACTIVITY_STATUS = { pending: "todo", in_progress: "in_progress", completed: "done" };

/**
 * Everything My Calendar shows, in one shape: the user's tasks, then the client tasks and meetings of their projects.
 * `kind` is "task", "activity_task" or "meeting". `source` is the row it came from.
 */
export function toCalendarItems(tasks, activities) {
  // Tasks in their dragged order
  const sortedTasks = [...tasks].sort((a, b) => a.sort_order - b.sort_order || a.created_at.localeCompare(b.created_at));
  return [
    ...sortedTasks.map((task) => ({
      key: `task-${task.id}`,
      kind: "task",
      title: task.title,
      date: task.due_date,
      time: task.due_time,
      status: task.status,
      detail: `${TASK_PRIORITY_LABELS[task.priority]} priority`,
      projectId: task.project_id,
      clientId: task.client_id,
      source: task,
    })),
    ...activities.tasks.map((task) => ({
      key: `activity-task-${task.id}`,
      kind: "activity_task",
      title: task.title,
      date: task.eta_date,
      time: task.eta_time,
      status: ACTIVITY_STATUS[task.status],
      detail: `Client task · ${task.project_name}`,
      projectId: task.project_id,
      clientId: task.client_id,
      source: task,
    })),
    ...activities.meetings.map((meeting) => ({
      key: `meeting-${meeting.id}`,
      kind: "meeting",
      title: meeting.title,
      date: meeting.from_date,
      time: meeting.from_time,
      status: ACTIVITY_STATUS[meeting.status],
      detail: `Meeting · ${meeting.project_name}`,
      projectId: meeting.project_id,
      clientId: meeting.client_id,
      source: meeting,
    })),
  ];
}

// Dated items by day, such as "2026-12-18". Tasks come first, in their dragged order, then the activities
export function groupByDate(items) {
  const byDate = new Map();
  for (const item of items) {
    if (!item.date) continue;
    byDate.set(item.date, [...(byDate.get(item.date) ?? []), item]);
  }
  return byDate;
}
