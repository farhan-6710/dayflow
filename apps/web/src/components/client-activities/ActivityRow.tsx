import { useMutation, useQueryClient } from "@tanstack/react-query";
import { Circle, CircleCheck, Pencil, Trash2 } from "lucide-react";

import ActivityStatusBadge from "@/components/client-activities/ActivityStatusBadge";
import RowActionsMenu from "@/components/shared/RowActionsMenu";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { cn } from "@/lib/utils";
import { updateActivityStatus } from "@/services/client-activities/clientActivitiesService";
import type { ActivityListRow } from "@/types/client-activities/activityRow";
import { isActivityOpen } from "@/utils/client-activities/isActivityOpen";
import { showToast } from "@/utils/shared/showToast";

type ActivityRowProps = {
  row: ActivityListRow;
  canEdit: boolean;
  /** Who "Raised by" names: "client", or "you" in the client portal */
  clientLabel: string;
  onEdit: (row: ActivityListRow) => void;
  onDelete: (row: ActivityListRow) => void;
};

export default function ActivityRow({ row, canEdit, clientLabel, onEdit, onDelete }: ActivityRowProps) {
  const queryClient = useQueryClient();

  const { kind } = row.source;
  const isOpen = isActivityOpen(row.status);
  const StatusIcon = isOpen ? Circle : CircleCheck;
  const details = row.raisedBy === "client" ? [...row.meta, `Raised by ${clientLabel}`] : row.meta;

  // Complete or reopen the activity, then refresh the activities
  const statusMutation = useMutation({
    mutationFn: () => updateActivityStatus(kind, row.id, isOpen ? "completed" : "pending"),
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.ACTIVITIES });
      showToast("success", isOpen ? "Marked completed." : "Moved back to open.");
    },
    onError: () => showToast("error", `Couldn't update the ${kind}. Please try again.`),
  });

  // Without edit rights the row only shows the activity
  if (!canEdit) {
    return (
      <li className="flex items-start gap-3 border-b border-border px-2 py-2.5 transition-colors last:border-b-0 hover:bg-accent">
        <StatusIcon className="mt-1 size-4 shrink-0 text-muted-foreground" aria-hidden="true" />
        <div className="min-w-0 flex-1">
          <p className="break-words">{row.title}</p>
          <p className="text-sm text-muted-foreground">{details.join(" · ")}</p>
        </div>
        <div className="flex min-h-10 shrink-0 items-center gap-1">
          <ActivityStatusBadge status={row.status} />
        </div>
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
        className="mt-0.5 rounded-sm outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50 disabled:opacity-50"
      >
        <StatusIcon
          className={cn("size-4 shrink-0", isOpen ? "text-muted-foreground" : "text-primary")}
          aria-hidden="true"
        />
      </button>
      <div className="min-w-0 flex-1">
        <button
          type="button"
          disabled={statusMutation.isPending}
          onClick={() => statusMutation.mutate()}
          className="w-full rounded-sm text-left outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50 disabled:opacity-50"
        >
          <p className="break-words">{row.title}</p>
          <p className="text-sm text-muted-foreground">{details.join(" · ")}</p>
        </button>
      </div>
      <div className="flex min-h-10 shrink-0 items-center gap-1">
        <ActivityStatusBadge status={row.status} />
        <RowActionsMenu
          label={`Actions for ${row.title}`}
          actions={[
            { label: "Edit", icon: Pencil, onSelect: () => onEdit(row) },
            { label: "Delete", icon: Trash2, destructive: true, onSelect: () => onDelete(row) },
          ]}
        />
      </div>
    </li>
  );
}
