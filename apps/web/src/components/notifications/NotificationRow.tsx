import { useMutation, useQueryClient } from "@tanstack/react-query";
import { formatDistanceToNow } from "date-fns";
import { Check } from "lucide-react";

import { Button } from "@/components/ui/button";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { markNotificationRead } from "@/services/notifications/notificationsService";
import type { AppNotification } from "@/types/notifications/notification";
import { showToast } from "@/utils/shared/showToast";

export default function NotificationRow({ notification }: { notification: AppNotification }) {
  const queryClient = useQueryClient();

  // Mark it as read, then refresh the list and the bell's count
  const readMutation = useMutation({
    mutationFn: () => markNotificationRead(notification.id),
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.NOTIFICATIONS });
      showToast("success", "Marked as read.");
    },
    onError: () => showToast("error", "Couldn't update that notification. Please try again."),
  });

  return (
    <li className="flex items-start gap-2 border-b border-border py-2.5 last:border-b-0">
      <div className="min-w-0 flex-1">
        <p className="break-words">{notification.title}</p>
        <p className="text-sm text-pretty text-muted-foreground">{notification.message}</p>
        <p className="mt-0.5 text-xs text-muted-foreground">
          {formatDistanceToNow(new Date(notification.created_at), { addSuffix: true })}
        </p>
      </div>
      {/* Stays disabled after saving, until the refreshed list drops this row */}
      <Button
        variant="ghost"
        className="h-10 shrink-0"
        disabled={readMutation.isPending || readMutation.isSuccess}
        onClick={() => readMutation.mutate()}
      >
        <Check aria-hidden="true" />
        Mark read
      </Button>
    </li>
  );
}
