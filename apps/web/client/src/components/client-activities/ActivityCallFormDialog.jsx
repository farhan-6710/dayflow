import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";

import ActivityCallFormFields from "@/components/client-activities/ActivityCallFormFields";
import FormDialog from "@/components/shared/FormDialog";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useUnsavedDialog } from "@/hooks/unsaved-changes/useUnsavedDialog";
import { createActivityCall, updateActivityCall } from "@/services/client-activities/activitiesService";
import { showToast } from "@/utils/shared/showToast";

const DEFAULT_CALL_MINUTES = 30;

// call: null adds a new call
// projectId: set on a project page. Otherwise the user picks one of `projects`
export default function ActivityCallFormDialog({
  call,
  projectId = "",
  projects,
  raisedBy,
  onClose,
  onDelete,
}) {
  const queryClient = useQueryClient();

  // The form starts from the saved call, or the defaults for a new one
  const savedForm = {
    projectId: call?.project_id ?? projectId,
    title: call?.title ?? "",
    description: call?.description ?? "",
    status: call?.status ?? "pending",
    startDate: call?.start_date ?? "",
    startTime: call?.start_time ?? "",
    durationMinutes: String(call?.duration_minutes ?? DEFAULT_CALL_MINUTES),
  };
  const [form, setForm] = useState(savedForm);

  // Check the form. Update the call, or create a new one, then refresh the activities and close the dialog
  const saveMutation = useMutation({
    mutationFn: () => {
      const hasDuration = Number(form.durationMinutes) > 0;
      if (!form.projectId || !form.title.trim() || !form.startDate || !form.startTime || !hasDuration) {
        throw new Error("Fill in the required fields.");
      }

      const payload = {
        title: form.title.trim(),
        description: form.description.trim() || null,
        status: form.status,
        start_date: form.startDate,
        start_time: form.startTime,
        duration_minutes: Number(form.durationMinutes),
      };
      return call
        ? updateActivityCall(call.id, payload)
        : createActivityCall({ project_id: form.projectId, raised_by: raisedBy, ...payload });
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.ACTIVITIES });
      showToast("success", call ? "Call updated." : "Call created.");
      onClose();
    },
    onError: (error) => showToast("error", error.message),
  });

  const close = useUnsavedDialog({
    id: "activity-call-dialog",
    isDirty: JSON.stringify(form) !== JSON.stringify(savedForm),
    isCreate: !call,
    onSave: saveMutation.mutateAsync,
    onClose,
  });

  const onSubmit = (event) => {
    event.preventDefault();
    saveMutation.mutate();
  };

  return (
    <FormDialog
      title={call ? "Edit call" : "New call"}
      description="A scheduled call and how long it runs."
      submitLabel={call ? "Save call" : "Create call"}
      saving={saveMutation.isPending}
      onClose={close}
      onSubmit={onSubmit}
      onDelete={onDelete}
    >
      <ActivityCallFormFields
        form={form}
        onChange={setForm}
        disabled={saveMutation.isPending}
        projects={projects}
      />
    </FormDialog>
  );
}
