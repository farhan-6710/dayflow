import NotificationRow from "@/components/notifications/NotificationRow";
import EmptyState from "@/components/shared/EmptyState";
import Reveal from "@/components/shared/Reveal";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";
import type { AppNotification } from "@/types/notifications/notification";

type NotificationListProps = {
  title?: string;
  notifications: AppNotification[];
  emptyLabel: string;
};

export default function NotificationList({ title, notifications, emptyLabel }: NotificationListProps) {
  return (
    <Reveal as="section" className={cn(panelClassName, "min-w-0 p-5")}>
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
    </Reveal>
  );
}
