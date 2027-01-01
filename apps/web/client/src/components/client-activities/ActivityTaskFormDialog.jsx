import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";

import ActivityTaskFormFields from "@/components/client-activities/ActivityTaskFormFields";
import FormDialog from "@/components/shared/FormDialog";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useCloseFormDialog } from "@/hooks/unsaved-changes/useCloseFormDialog";
import { createActivityTask, updateActivityTask } from "@/services/client-activities/activitiesService";
import { showToast } from "@/utils/shared/showToast";

// task: null adds a new task
// projectId: set on a project page. Otherwise the user picks one of `projects`
export default function ActivityTaskFormDialog({
  task,
  projectId = "",
  projects,
  raisedBy,
  onClose,
  onDelete,
}) {
  const queryClient = useQueryClient();

  // The form starts from the saved task, or the defaults for a new one
  const savedForm = {
    projectId: task?.project_id ?? projectId,
    title: task?.title ?? "",
    description: task?.description ?? "",
    status: task?.status ?? "pending",
    priority: task?.priority ?? "medium",
    etaDate: task?.eta_date ?? "",
    etaTime: task?.eta_time ?? "",
  };
  const [form, setForm] = useState(savedForm);

  // Check the form. Update the task, or create a new one, then refresh the activities and close the dialog
  const saveMutation = useMutation({
    mutationFn: () => {
      if (!form.projectId || !form.title.trim() || !form.etaDate || !form.etaTime) {
        throw new Error("Fill in the required fields.");
      }

      const taskToSave = {
        title: form.title.trim(),
        description: form.description.trim() || null,
        status: form.status,
        priority: form.priority,
        eta_date: form.etaDate,
        eta_time: form.etaTime,
      };
      return task
        ? updateActivityTask(task.id, taskToSave)
        : createActivityTask({ project_id: form.projectId, raised_by: raisedBy, ...taskToSave });
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.ACTIVITIES });
      showToast("success", task ? "Task updated." : "Task created.");
      onClose();
    },
    onError: (error) => showToast("error", error.message),
  });

  const close = useCloseFormDialog({
    id: "activity-task-dialog",
    hasUnsavedChanges: JSON.stringify(form) !== JSON.stringify(savedForm),
    isCreate: !task,
    onSave: saveMutation.mutateAsync,
    onClose,
  });

  const onSubmit = (event) => {
    event.preventDefault();
    saveMutation.mutate();
  };

  return (
    <FormDialog
      title={task ? "Edit task" : "New task"}
      description="A piece of client work with a due date."
      submitLabel={task ? "Save task" : "Create task"}
      saving={saveMutation.isPending}
      onClose={close}
      onSubmit={onSubmit}
      onDelete={onDelete}
    >
      <ActivityTaskFormFields
        form={form}
        onChange={setForm}
        disabled={saveMutation.isPending}
        projects={projects}
      />
    </FormDialog>
  );
}
