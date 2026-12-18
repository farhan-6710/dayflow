import ActivityCallFormDialog from "@/components/client-activities/ActivityCallFormDialog";
import ActivityMeetingFormDialog from "@/components/client-activities/ActivityMeetingFormDialog";
import ActivityTaskFormDialog from "@/components/client-activities/ActivityTaskFormDialog";
import type { ActivityProjectOption } from "@/types/client-activities/activityForms";
import type { ActivityKind, ActivityListRow } from "@/types/client-activities/activityRow";
import type { ClientActivityRaisedBy } from "@/types/client-activities/clientActivity";

type ActivityFormDialogProps = {
  kind: ActivityKind;
  /** Null adds a new activity of this kind */
  row: ActivityListRow | null;
  projectId?: string;
  projects?: ActivityProjectOption[];
  raisedBy: ClientActivityRaisedBy;
  onClose: () => void;
  onDelete: (row: ActivityListRow) => void;
};

// Opens the form that belongs to the kind: task, meeting or call
export default function ActivityFormDialog({
  kind,
  row,
  projectId,
  projects,
  raisedBy,
  onClose,
  onDelete,
}: ActivityFormDialogProps) {
  const source = row?.source;
  const deleteRow = row ? () => onDelete(row) : undefined;

  if (kind === "task") {
    return (
      <ActivityTaskFormDialog
        task={source?.kind === "task" ? source.item : null}
        projectId={projectId}
        projects={projects}
        raisedBy={raisedBy}
        onClose={onClose}
        onDelete={deleteRow}
      />
    );
  }

  if (kind === "meeting") {
    return (
      <ActivityMeetingFormDialog
        meeting={source?.kind === "meeting" ? source.item : null}
        projectId={projectId}
        projects={projects}
        raisedBy={raisedBy}
        onClose={onClose}
        onDelete={deleteRow}
      />
    );
  }

  return (
    <ActivityCallFormDialog
      call={source?.kind === "call" ? source.item : null}
      projectId={projectId}
      projects={projects}
      raisedBy={raisedBy}
      onClose={onClose}
      onDelete={deleteRow}
    />
  );
}
