

/** A user's day-to-day items: tasks, reminders, todos and notifications, as stored. */
export type TaskStatus = "todo" | "in_progress" | "done" | "missed";

export type TaskPriority = "low" | "medium" | "high";

export type Task = {
  id: string;
  user_id: string;
  title: string;
  description: string | null;
  status: TaskStatus;
  priority: TaskPriority;
  due_date: string | null;
  due_time: string | null;
  sort_order: number;
  created_at: string;
  updated_at: string;
};

/** What the task form holds while it is being filled in */
export type TaskForm = {
  title: string;
  description: string;
  priority: TaskPriority;
  status: TaskStatus;
  dueDate: string;
  dueTime: string;
};
