import ActivityCallFormDialog from "@/components/client-activities/ActivityCallFormDialog";
import ActivityMeetingFormDialog from "@/components/client-activities/ActivityMeetingFormDialog";
import ActivityTaskFormDialog from "@/components/client-activities/ActivityTaskFormDialog";

// Opens the form that belongs to the kind: task, meeting or call
// row: null adds a new activity of this kind
export default function ActivityFormDialog({
  kind,
  row,
  projectId,
  projects,
  raisedBy,
  onClose,
  onDelete,
}) {
  const item = row?.source.item ?? null;
  const deleteRow = row ? () => onDelete(row) : undefined;

  if (kind === "task") {
    return (
      <ActivityTaskFormDialog
        task={item}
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
        meeting={item}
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
      call={item}
      projectId={projectId}
      projects={projects}
      raisedBy={raisedBy}
      onClose={onClose}
      onDelete={deleteRow}
    />
  );
}
