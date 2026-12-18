/// Table and column names, the only place they appear (web: `services/db.ts`).
abstract final class Db {
  static const reminders = 'df_reminders';
  static const reminderColumns =
      'id, title, description, reminder_time, days_of_week, is_disabled, disabled_until';
  static const tasks = 'df_tasks';
  static const taskColumns =
      'id, title, status, due_date, due_time, sort_order, created_at';
  static const todos = 'df_todos';
  static const todoColumns =
      'id, title, description, status, sort_order, created_at';
}
