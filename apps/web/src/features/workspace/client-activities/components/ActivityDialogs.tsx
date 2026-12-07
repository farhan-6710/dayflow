import { ActivityCallDialog } from "@/features/workspace/client-activities/components/ActivityCallDialog";
import { ActivityMeetingDialog } from "@/features/workspace/client-activities/components/ActivityMeetingDialog";
import { ActivityTaskDialog } from "@/features/workspace/client-activities/components/ActivityTaskDialog";
import type { useClientActivities } from "@/features/workspace/client-activities/hooks/useClientActivities";
import type { ActivityItem, ActivityKind } from "@/features/workspace/client-activities/types/components";
import type { Project } from "@/shared/types/types";

export type ActivityDialogState = { kind: ActivityKind; source: ActivityItem | null } | null;

type ActivityDialogsProps = {
  dialog: ActivityDialogState;
  onClose: () => void;
  activities: ReturnType<typeof useClientActivities>;
  fixedProjectId?: string;
  projectOptions?: Project[];
};

/** The create / edit dialog for each activity type. Delete from a dialog hands off to the list's confirm modal. */
export function ActivityDialogs({ dialog, onClose, activities, fixedProjectId, projectOptions }: ActivityDialogsProps) {
  const source = dialog?.source ?? null;
  const shared = { onOpenChange: (open: boolean) => !open && onClose(), fixedProjectId, projectOptions };

  function deleteFromDialog(kind: ActivityKind) {
    if (source?.kind !== kind) {
      return undefined;
    }
    return () => {
      const row = activities.rows[kind].find((entry) => entry.id === source.item.id);
      onClose();
      if (row) activities.setRowToDelete(row);
    };
  }

  return (
    <>
      <ActivityTaskDialog
        {...shared}
        open={dialog?.kind === "task"}
        item={source?.kind === "task" ? source.item : null}
        onSave={activities.saveTask}
        onDelete={deleteFromDialog("task")}
      />
      <ActivityMeetingDialog
        {...shared}
        open={dialog?.kind === "meeting"}
        item={source?.kind === "meeting" ? source.item : null}
        onSave={activities.saveMeeting}
        onDelete={deleteFromDialog("meeting")}
      />
      <ActivityCallDialog
        {...shared}
        open={dialog?.kind === "call"}
        item={source?.kind === "call" ? source.item : null}
        onSave={activities.saveCall}
        onDelete={deleteFromDialog("call")}
      />
    </>
  );
}
