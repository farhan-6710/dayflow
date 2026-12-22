import { useMutation, useQueryClient } from "@tanstack/react-query";
import { Pencil, Trash2, Video } from "lucide-react";

import RowActionsMenu from "@/components/shared/RowActionsMenu";
import { Checkbox } from "@/components/ui/checkbox";
import ActivityStatusBadge from "@/components/client-activities/ActivityStatusBadge";
import { Button } from "@/components/ui/button";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { updateActivityStatus } from "@/services/client-activities/activitiesService";
import { isActivityOpen } from "@/utils/client-activities/isActivityOpen";
import { showToast } from "@/utils/shared/showToast";

// The text and its status: under each other on a narrow panel, side by side on a wider one
const CONTENT_CLASS = "flex min-w-0 flex-1 flex-col items-start gap-2 @md:flex-row @md:gap-3";

// The status of a row. An open meeting also gets the button to its Google Meet
function ActivityRowStatus({ row }) {
  return (
    <div className="flex shrink-0 items-center gap-2 @md:min-h-10">
      {row.meetLink && (
        <Button asChild variant="outline" className="h-10">
          <a href={row.meetLink} target="_blank" rel="noreferrer" aria-label={`Join "${row.title}" on Google Meet`}>
            <Video aria-hidden="true" />
            Join
          </a>
        </Button>
      )}
      <ActivityStatusBadge status={row.status} />
    </div>
  );
}

// keepMenuSpace: leaves room for the menu in rows without one, so the statuses line up in a mixed list
// clientLabel: who "Raised by" names: "client", or "you" in the client portal
export default function ActivityRow({ row, canEdit, keepMenuSpace, clientLabel, onEdit, onDelete }) {
  const queryClient = useQueryClient();

  const { kind } = row.source;
  const isOpen = isActivityOpen(row.status);
  const details = row.raisedBy === "client" ? [...row.meta, `Raised by ${clientLabel}`] : row.meta;

  // Complete or reopen the activity, then refresh the activities
  const statusMutation = useMutation({
    mutationFn: () => updateActivityStatus(kind, row.id, { status: isOpen ? "completed" : "pending" }),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.ACTIVITIES });
      showToast("success", isOpen ? "Marked completed." : "Moved back to open.");
    },
    onError: (error) => showToast("error", error.message),
  });

  // Only the checkbox completes or reopens the activity. Its clickable area is larger than the box
  return (
    <li className="flex items-start gap-3 border-b border-border px-2 py-2.5 last:border-b-0">
      <Checkbox
        checked={!isOpen}
        disabled={!canEdit || statusMutation.isPending}
        onCheckedChange={() => statusMutation.mutate()}
        aria-label={isOpen ? `Mark "${row.title}" completed` : `Reopen "${row.title}"`}
        className="relative mt-1 after:absolute after:-inset-2.5"
      />
      <div className={CONTENT_CLASS}>
        <div className="w-full min-w-0 @md:flex-1">
          <p className="break-words">{row.title}</p>
          <p className="text-sm text-muted-foreground">{details.join(" · ")}</p>
        </div>
        <ActivityRowStatus row={row} />
      </div>
      {canEdit && (
        <RowActionsMenu
          label={`Actions for ${row.title}`}
          actions={[
            { label: "Edit", icon: Pencil, onSelect: () => onEdit(row) },
            { label: "Delete", icon: Trash2, destructive: true, onSelect: () => onDelete(row) },
          ]}
        />
      )}
      {!canEdit && keepMenuSpace && <span className="size-10 shrink-0" aria-hidden="true" />}
    </li>
  );
}
