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

export type ReminderDayKey = "mon" | "tue" | "wed" | "thu" | "fri" | "sat" | "sun";

export type Reminder = {
  id: string;
  user_id: string;
  title: string;
  description: string | null;
  reminder_time: string;
  days_of_week: ReminderDayKey[];
  is_disabled: boolean;
  disabled_until: string | null;
  created_at: string;
  updated_at: string;
};

export type NotificationType = "reminder" | "task";

export type AppNotification = {
  id: string;
  user_id: string;
  notification_type: NotificationType;
  title: string;
  message: string;
  status: "unread" | "read";
  related_id: string | null;
  created_at: string;
  read_at: string | null;
};

export type TodoStatus = "pending" | "completed";

export type Todo = {
  id: string;
  user_id: string;
  title: string;
  description: string | null;
  status: TodoStatus;
  sort_order: number;
  created_at: string;
  updated_at: string;
};
