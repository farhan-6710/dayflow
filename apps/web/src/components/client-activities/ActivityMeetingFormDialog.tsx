import { useState, type FormEvent } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";

import ActivityMeetingFormFields from "@/components/client-activities/ActivityMeetingFormFields";
import FormDialog from "@/components/shared/FormDialog";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useUnsavedDialog } from "@/hooks/unsaved-changes/useUnsavedDialog";
import {
  createClientActivityMeeting,
  updateClientActivityMeeting,
} from "@/services/client-activities/clientActivityMeetingsService";
import type { ActivityMeetingForm } from "@/types/client-activities/activityForms";
import type { ClientActivityMeeting, ClientActivityRaisedBy } from "@/types/client-activities/clientActivity";
import type { Project } from "@/types/projects/project";
import { showToast } from "@/utils/shared/showToast";

type ActivityMeetingFormDialogProps = {
  /** Null adds a new meeting */
  meeting: ClientActivityMeeting | null;
  /** Set on a project page. Otherwise the user picks one of `projects` */
  projectId?: string;
  projects?: Project[];
  raisedBy: ClientActivityRaisedBy;
  onClose: () => void;
  onDelete?: () => void;
};

export default function ActivityMeetingFormDialog(props: ActivityMeetingFormDialogProps) {
  const { meeting, projectId = "", projects, raisedBy, onClose, onDelete } = props;
  const queryClient = useQueryClient();

  // The form starts from the saved meeting, or the defaults for a new one
  const savedForm: ActivityMeetingForm = {
    projectId: meeting?.project_id ?? projectId,
    title: meeting?.title ?? "",
    description: meeting?.description ?? "",
    status: meeting?.status ?? "pending",
    venue: meeting?.venue ?? "online",
    fromDate: meeting?.from_date ?? "",
    fromTime: meeting?.from_time ?? "",
    toDate: meeting?.to_date ?? "",
    toTime: meeting?.to_time ?? "",
  };
  const [form, setForm] = useState(savedForm);

  // Update the meeting, or create a new one, then refresh the activities and close the dialog
  const saveMutation = useMutation({
    mutationFn: () => {
      const input = {
        title: form.title,
        description: form.description,
        status: form.status,
        venue: form.venue,
        fromDate: form.fromDate,
        fromTime: form.fromTime,
        toDate: form.toDate,
        toTime: form.toTime,
      };
      return meeting
        ? updateClientActivityMeeting(meeting.id, input)
        : createClientActivityMeeting(form.projectId, { ...input, raisedBy });
    },
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.ACTIVITIES });
      showToast("success", meeting ? "Meeting updated." : "Meeting created.");
      onClose();
    },
    onError: (error) => showToast("error", error.message || "Couldn't save the meeting."),
  });

  const endsTooEarly = form.fromDate !== "" && form.toDate !== "" && form.toDate < form.fromDate;

  // Check the form, then save. Throws on failure, so the unsaved changes question stays open
  const save = async () => {
    const hasStart = form.fromDate && form.fromTime;
    const hasEnd = form.toDate && form.toTime && !endsTooEarly;
    if (!form.projectId || !form.title.trim() || !hasStart || !hasEnd) {
      showToast("error", "Fill in the required fields.");
      throw new Error("A project, title, and a start and end in the right order are required.");
    }
    await saveMutation.mutateAsync();
  };

  const close = useUnsavedDialog({
    id: "activity-meeting-dialog",
    isDirty: JSON.stringify(form) !== JSON.stringify(savedForm),
    isCreate: !meeting,
    onSave: save,
    onClose,
  });

  // The user has already seen the error as a toast
  const onSubmit = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    save().catch(() => undefined);
  };

  return (
    <FormDialog
      title={meeting ? "Edit meeting" : "New meeting"}
      description="When and where you're meeting."
      submitLabel={meeting ? "Save meeting" : "Create meeting"}
      saving={saveMutation.isPending}
      onClose={close}
      onSubmit={onSubmit}
      onDelete={onDelete}
    >
      <ActivityMeetingFormFields
        form={form}
        onChange={setForm}
        disabled={saveMutation.isPending}
        projects={projects}
        endsTooEarly={endsTooEarly}
      />
    </FormDialog>
  );
}
