import { useMutation, useQueryClient } from "@tanstack/react-query";
import { Circle, CircleCheck, Pencil, Trash2 } from "lucide-react";

import ActivityStatusBadge from "@/components/client-activities/ActivityStatusBadge";
import RowActionsMenu from "@/components/shared/RowActionsMenu";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { cn } from "@/lib/utils";
import { updateActivityStatus } from "@/services/client-activities/activitiesService";
import { isActivityOpen } from "@/utils/client-activities/isActivityOpen";
import { showToast } from "@/utils/shared/showToast";

// The text and its status: under each other on a narrow panel, side by side on a wider one
const CONTENT_CLASS = "flex min-w-0 flex-1 flex-col items-start gap-2 @md:flex-row @md:gap-3";

// keepMenuSpace: leaves room for the menu in rows without one, so the statuses line up in a mixed list
// clientLabel: who "Raised by" names: "client", or "you" in the client portal
export default function ActivityRow({ row, canEdit, keepMenuSpace, clientLabel, onEdit, onDelete }) {
  const queryClient = useQueryClient();

  const { kind } = row.source;
  const isOpen = isActivityOpen(row.status);
  const StatusIcon = isOpen ? Circle : CircleCheck;
  const details = row.raisedBy === "client" ? [...row.meta, `Raised by ${clientLabel}`] : row.meta;

  // Complete or reopen the activity, then refresh the activities
  const statusMutation = useMutation({
    mutationFn: () => updateActivityStatus(kind, row.id, { status: isOpen ? "completed" : "pending" }),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.ACTIVITIES });
      showToast("success", isOpen ? "Marked completed." : "Moved back to open.");
    },
    onError: () => showToast("error", `Couldn't update the ${kind}. Please try again.`),
  });

  // Without edit rights the row only shows the activity
  if (!canEdit) {
    return (
      <li className="flex items-start gap-3 border-b border-border px-2 py-2.5 transition-colors last:border-b-0 hover:bg-accent">
        <StatusIcon className="mt-1 size-4 shrink-0 text-muted-foreground" aria-hidden="true" />
        <div className={CONTENT_CLASS}>
          <div className="w-full min-w-0 @md:flex-1">
            <p className="break-words">{row.title}</p>
            <p className="text-sm text-muted-foreground">{details.join(" · ")}</p>
          </div>
          <div className="flex shrink-0 items-center @md:min-h-10">
            <ActivityStatusBadge status={row.status} />
          </div>
        </div>
        {keepMenuSpace && <span className="size-10 shrink-0" aria-hidden="true" />}
      </li>
    );
  }

  // Clicking the icon or the text completes or reopens the activity
  return (
    <li className="flex items-start gap-3 border-b border-border px-2 py-2.5 transition-colors last:border-b-0 hover:bg-accent">
      <button
        type="button"
        disabled={statusMutation.isPending}
        aria-label={isOpen ? `Mark "${row.title}" completed` : `Reopen "${row.title}"`}
        aria-pressed={!isOpen}
        onClick={() => statusMutation.mutate()}
        className="mt-1 flex rounded-sm outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50 disabled:opacity-50"
      >
        <StatusIcon
          className={cn("size-4 shrink-0", isOpen ? "text-muted-foreground" : "text-primary")}
          aria-hidden="true"
        />
      </button>
      <div className={CONTENT_CLASS}>
        <button
          type="button"
          disabled={statusMutation.isPending}
          onClick={() => statusMutation.mutate()}
          className="w-full min-w-0 rounded-sm text-left outline-none @md:flex-1 focus-visible:ring-[3px] focus-visible:ring-ring/50 disabled:opacity-50"
        >
          <p className="break-words">{row.title}</p>
          <p className="text-sm text-muted-foreground">{details.join(" · ")}</p>
        </button>
        <div className="flex shrink-0 items-center @md:min-h-10">
          <ActivityStatusBadge status={row.status} />
        </div>
      </div>
      <RowActionsMenu
        label={`Actions for ${row.title}`}
        actions={[
          { label: "Edit", icon: Pencil, onSelect: () => onEdit(row) },
          { label: "Delete", icon: Trash2, destructive: true, onSelect: () => onDelete(row) },
        ]}
      />
    </li>
  );
}
