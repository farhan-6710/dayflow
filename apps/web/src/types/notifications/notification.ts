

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
