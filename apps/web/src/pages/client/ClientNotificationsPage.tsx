import { useQuery } from "@tanstack/react-query";

import NotificationList from "@/components/notifications/NotificationList";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PageHeader from "@/components/shared/PageHeader";
import TableSkeleton from "@/components/shared/TableSkeleton";
import { NOTIFICATION_SKELETON_CELLS } from "@/constants/notifications/notificationSkeleton";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { fetchUnreadNotifications } from "@/services/notifications/notificationsService";

export default function ClientNotificationsPage() {
  const { user } = useAuth();
  const userId = user?.id ?? "";

  // Get the unread notifications
  const notifications = useQuery({
    queryKey: QUERY_KEYS.NOTIFICATIONS_OF_USER(userId),
    queryFn: () => fetchUnreadNotifications(userId),
  });

  // Render the notifications page
  return (
    <>
      <PageHeader heading="Notifications" description="Unread updates on your account." />
      {notifications.isError && (
        <div className="mb-4">
          <ErrorBanner
            message="Couldn't load your notifications."
            onRetry={() => void notifications.refetch()}
          />
        </div>
      )}
      {notifications.isPending && <TableSkeleton rows={2} panel cells={NOTIFICATION_SKELETON_CELLS} />}
      {notifications.data && (
        <NotificationList notifications={notifications.data} emptyLabel="You have no unread notifications." />
      )}
    </>
  );
}
