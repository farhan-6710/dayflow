// Everything that is not completed is open, also a task marked Overdue
export function isTaskOpen(task) {
  return task.status !== "done";
}

// Open, with a due date before `today` ("2026-12-22")
export function isTaskOverdue(task, today) {
  return isTaskOpen(task) && Boolean(task.due_date) && task.due_date < today;
}
