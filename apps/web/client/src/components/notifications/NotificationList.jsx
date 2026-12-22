import NotificationRow from "@/components/notifications/NotificationRow";
import EmptyState from "@/components/shared/EmptyState";
import FadeIn from "@/components/shared/FadeIn";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";

// One panel of unread notifications, or its empty message
export default function NotificationList({ title, notifications, emptyLabel }) {
  return (
    <FadeIn as="section" className={cn(panelClassName, "min-w-0 p-5")}>
      {title && <h2 className="text-xl">{title}</h2>}
      {notifications.length > 0 ? (
        <ul className="mt-2">
          {notifications.map((notification) => (
            <NotificationRow key={notification.id} notification={notification} />
          ))}
        </ul>
      ) : (
        <EmptyState
          bare
          className="py-6"
          image="icon-empty-notifications"
          title="All caught up"
          description={emptyLabel}
        />
      )}
    </FadeIn>
  );
}
