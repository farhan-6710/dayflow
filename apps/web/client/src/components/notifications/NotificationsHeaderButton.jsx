import { useQuery } from "@tanstack/react-query";
import { Bell } from "lucide-react";
import { Link } from "react-router";

import { WORKSPACE_NOTIFICATIONS_PATH } from "@/constants/routes/workspaceRoutes";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { fetchUnreadNotifications } from "@/services/notifications/notificationsService";
import { Button } from "@/components/ui/button";

// The bell in the header, with the number of unread notifications
export default function NotificationsHeaderButton() {
  // Fetch how many notifications are unread using the notifications API
  const unread = useQuery({
    queryKey: QUERY_KEYS.UNREAD_NOTIFICATIONS,
    queryFn: fetchUnreadNotifications,
    meta: { keepOnNavigate: true },
  });
  const count = unread.data?.unread_notifications ?? 0;

  return (
    <Button
      asChild
      variant="ghost"
      size="icon-lg"
      className="relative"
      aria-label={count > 0 ? `Open notifications, ${count} unread` : "Open notifications"}
    >
      <Link to={WORKSPACE_NOTIFICATIONS_PATH}>
        <Bell aria-hidden="true" />
        {count > 0 && (
          <span
            aria-hidden="true"
            className="absolute top-0.5 right-0.5 flex h-4.5 min-w-4.5 items-center justify-center rounded-full bg-brand-face px-1 text-[0.6875rem] leading-none text-brand-foreground tabular-nums"
          >
            {count > 9 ? "9+" : count}
          </span>
        )}
      </Link>
    </Button>
  );
}
