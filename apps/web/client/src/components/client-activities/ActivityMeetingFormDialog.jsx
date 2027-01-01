import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { Loader2 } from "lucide-react";

import ActivityMeetingFormFields from "@/components/client-activities/ActivityMeetingFormFields";
import MeetLink from "@/components/client-activities/MeetLink";
import FormDialog from "@/components/shared/FormDialog";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useCloseFormDialog } from "@/hooks/unsaved-changes/useCloseFormDialog";
import { createActivityMeeting, updateActivityMeeting } from "@/services/client-activities/activitiesService";
import { showToast } from "@/utils/shared/showToast";

// meeting: null adds a new meeting
// projectId: set on a project page. Otherwise the user picks one of `projects`
export default function ActivityMeetingFormDialog({
  meeting,
  projectId = "",
  projects,
  raisedBy,
  onClose,
  onDelete,
}) {
  const queryClient = useQueryClient();

  // The form starts from the saved meeting, or the defaults for a new one
  const savedForm = {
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

  const endsTooEarly = form.fromDate !== "" && form.toDate !== "" && form.toDate < form.fromDate;

  // Check the form. Update the meeting, or create a new one, then refresh the activities and close the dialog
  const saveMutation = useMutation({
    mutationFn: () => {
      const hasStart = form.fromDate && form.fromTime;
      const hasEnd = form.toDate && form.toTime && !endsTooEarly;
      if (!form.projectId || !form.title.trim() || !hasStart || !hasEnd) {
        throw new Error("Fill in the required fields.");
      }

      const meetingToSave = {
        title: form.title.trim(),
        description: form.description.trim() || null,
        status: form.status,
        venue: form.venue,
        from_date: form.fromDate,
        from_time: form.fromTime,
        to_date: form.toDate,
        to_time: form.toTime,
      };
      return meeting
        ? updateActivityMeeting(meeting.id, meetingToSave)
        : createActivityMeeting({ project_id: form.projectId, raised_by: raisedBy, ...meetingToSave });
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.ACTIVITIES });
      showToast("success", meeting ? "Meeting updated." : "Meeting created.");
      onClose();
    },
    onError: (error) => showToast("error", error.message),
  });

  const close = useCloseFormDialog({
    id: "activity-meeting-dialog",
    hasUnsavedChanges: JSON.stringify(form) !== JSON.stringify(savedForm),
    isCreate: !meeting,
    onSave: saveMutation.mutateAsync,
    onClose,
  });

  // One save at a time: getting a Meet link can take a while
  const onSubmit = (event) => {
    event.preventDefault();
    if (!saveMutation.isPending) saveMutation.mutate();
  };
  const isMakingLink = saveMutation.isPending && form.venue === "online" && !meeting?.meet_link;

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
      {meeting?.meet_link && <MeetLink link={meeting.meet_link} />}
      {isMakingLink && (
        <p role="status" className="flex items-center gap-2 text-sm text-muted-foreground">
          <Loader2 className="size-4 shrink-0 animate-spin" aria-hidden="true" />
          Your meeting link is being prepared. This might take a minute...
        </p>
      )}
    </FormDialog>
  );
}
