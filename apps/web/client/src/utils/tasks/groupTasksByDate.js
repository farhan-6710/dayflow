// Dated tasks by day, such as "2026-12-18", each day in its dragged order
export function groupTasksByDate(tasks) {
  const sorted = [...tasks].sort((a, b) => a.sort_order - b.sort_order || a.created_at.localeCompare(b.created_at));
  const tasksByDate = new Map();
  for (const task of sorted) {
    if (!task.due_date) continue;
    tasksByDate.set(task.due_date, [...(tasksByDate.get(task.due_date) ?? []), task]);
  }
  return tasksByDate;
}
