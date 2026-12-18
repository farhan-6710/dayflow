import { useState, type FormEvent } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";

import ActivityCallFormFields from "@/components/client-activities/ActivityCallFormFields";
import FormDialog from "@/components/shared/FormDialog";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useUnsavedDialog } from "@/hooks/unsaved-changes/useUnsavedDialog";
import {
  createClientActivityCall,
  updateClientActivityCall,
} from "@/services/client-activities/clientActivityCallsService";
import type { ActivityCallForm } from "@/types/client-activities/activityForms";
import type { ClientActivityCall, ClientActivityRaisedBy } from "@/types/client-activities/clientActivity";
import type { Project } from "@/types/projects/project";
import { showToast } from "@/utils/shared/showToast";

const DEFAULT_CALL_MINUTES = 30;

type ActivityCallFormDialogProps = {
  /** Null adds a new call */
  call: ClientActivityCall | null;
  /** Set on a project page. Otherwise the user picks one of `projects` */
  projectId?: string;
  projects?: Project[];
  raisedBy: ClientActivityRaisedBy;
  onClose: () => void;
  onDelete?: () => void;
};

export default function ActivityCallFormDialog({
  call,
  projectId = "",
  projects,
  raisedBy,
  onClose,
  onDelete,
}: ActivityCallFormDialogProps) {
  const queryClient = useQueryClient();

  // The form starts from the saved call, or the defaults for a new one
  const savedForm: ActivityCallForm = {
    projectId: call?.project_id ?? projectId,
    title: call?.title ?? "",
    description: call?.description ?? "",
    status: call?.status ?? "pending",
    startDate: call?.start_date ?? "",
    startTime: call?.start_time ?? "",
    durationMinutes: String(call?.duration_minutes ?? DEFAULT_CALL_MINUTES),
  };
  const [form, setForm] = useState(savedForm);

  // Update the call, or create a new one, then refresh the activities and close the dialog
  const saveMutation = useMutation({
    mutationFn: () => {
      const input = {
        title: form.title,
        description: form.description,
        status: form.status,
        startDate: form.startDate,
        startTime: form.startTime,
        durationMinutes: Number(form.durationMinutes),
      };
      return call
        ? updateClientActivityCall(call.id, input)
        : createClientActivityCall(form.projectId, { ...input, raisedBy });
    },
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.ACTIVITIES });
      showToast("success", call ? "Call updated." : "Call created.");
      onClose();
    },
    onError: (error) => showToast("error", error.message || "Couldn't save the call."),
  });

  // Check the form, then save. Throws on failure, so the unsaved changes question stays open
  const save = async () => {
    const isComplete = 
      form.projectId && form.title.trim() && form.startDate && form.startTime && Number(form.durationMinutes) > 0;
    if (!isComplete) {
      showToast("error", "Fill in the required fields.");
      throw new Error("A project, title, date, time and duration are required.");
    }
    await saveMutation.mutateAsync();
  };

  const close = useUnsavedDialog({
    id: "activity-call-dialog",
    isDirty: JSON.stringify(form) !== JSON.stringify(savedForm),
    isCreate: !call,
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
