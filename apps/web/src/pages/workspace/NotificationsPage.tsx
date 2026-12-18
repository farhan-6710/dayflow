import { useQuery } from "@tanstack/react-query";

import NotificationList from "@/components/notifications/NotificationList";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PageHeader from "@/components/shared/PageHeader";
import TableSkeleton from "@/components/shared/TableSkeleton";
import { NOTIFICATION_SKELETON_CELLS } from "@/constants/notifications/notificationSkeleton";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { fetchUnreadNotifications } from "@/services/notifications/notificationsService";

export default function NotificationsPage() {
  const { user } = useAuth();
  const userId = user?.id ?? "";

  // Get the unread notifications
  const notifications = useQuery({
    queryKey: QUERY_KEYS.NOTIFICATIONS_OF_USER(userId),
    queryFn: () => fetchUnreadNotifications(userId),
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
            onRetry={() => void notifications.refetch()}
          />
        </div>
      )}
      {notifications.isPending ? (
        <div className="grid min-w-0 items-start gap-4 lg:grid-cols-2">
          <TableSkeleton rows={2} panel title="Reminders" cells={NOTIFICATION_SKELETON_CELLS} />
          <TableSkeleton rows={2} panel title="Tasks" cells={NOTIFICATION_SKELETON_CELLS} />
        </div>
      ) : (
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
