import { useQuery } from "@tanstack/react-query";

import NotificationList from "@/components/notifications/NotificationList";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PageHeader from "@/components/shared/PageHeader";
import TableSkeleton from "@/components/shared/TableSkeleton";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { fetchUnreadNotifications } from "@/services/notifications/notificationsService";

/** Placeholder text shaped like one notification, for the loading skeleton. */
const NOTIFICATION_SKELETON_CELLS = [
  ["A notification title", "A short message about what happened", "2 hours ago"],
  "Mark read",
];

// Unread notifications
export default function NotificationsPage() {
  // Fetch the unread notifications using the notifications API
  const notifications = useQuery({
    queryKey: QUERY_KEYS.NOTIFICATIONS,
    queryFn: fetchUnreadNotifications,
  });

  const unread = notifications.data ?? [];

  // Render the notifications page
  return (
    <>
      <PageHeader heading="Notifications" description="Unread alerts for your reminders and tasks." />
      {notifications.isError && (
        <div className="mb-4">
          <ErrorBanner
            message="Couldn't load your notifications."
            onRetry={() => notifications.refetch()}
          />
        </div>
      )}
      {notifications.isPending && (
        <div className="grid min-w-0 items-start gap-4 lg:grid-cols-2">
          <TableSkeleton rows={2} panel title="Reminders" cells={NOTIFICATION_SKELETON_CELLS} />
          <TableSkeleton rows={2} panel title="Tasks" cells={NOTIFICATION_SKELETON_CELLS} />
        </div>
      )}
      {notifications.data && (
        <div className="grid min-w-0 items-start gap-4 lg:grid-cols-2">
          <NotificationList
            title="Reminders"
            notifications={unread.filter((item) => item.notification_type === "reminder")}
            emptyLabel="Alerts appear here when a reminder's time comes."
          />
          <NotificationList
            title="Tasks"
            notifications={unread.filter((item) => item.notification_type === "task")}
            emptyLabel="No unread task alerts."
          />
        </div>
      )}
    </>
  );
}
