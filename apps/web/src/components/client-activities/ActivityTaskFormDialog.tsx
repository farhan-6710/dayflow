import { useState, type FormEvent } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";

import ActivityTaskFormFields from "@/components/client-activities/ActivityTaskFormFields";
import FormDialog from "@/components/shared/FormDialog";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useUnsavedDialog } from "@/hooks/unsaved-changes/useUnsavedDialog";
import {
  createClientActivityTask,
  updateClientActivityTask,
} from "@/services/client-activities/clientActivityTasksService";
import type { ActivityTaskForm } from "@/types/client-activities/activityForms";
import type { ClientActivityTask, ClientActivityRaisedBy } from "@/types/client-activities/clientActivity";
import type { Project } from "@/types/projects/project";
import { showToast } from "@/utils/shared/showToast";

type ActivityTaskFormDialogProps = {
  /** Null adds a new task */
  task: ClientActivityTask | null;
  /** Set on a project page. Otherwise the user picks one of `projects` */
  projectId?: string;
  projects?: Project[];
  raisedBy: ClientActivityRaisedBy;
  onClose: () => void;
  onDelete?: () => void;
};

export default function ActivityTaskFormDialog({
  task,
  projectId = "",
  projects,
  raisedBy,
  onClose,
  onDelete,
}: ActivityTaskFormDialogProps) {
  const queryClient = useQueryClient();

  // The form starts from the saved task, or the defaults for a new one
  const savedForm: ActivityTaskForm = {
    projectId: task?.project_id ?? projectId,
    title: task?.title ?? "",
    description: task?.description ?? "",
    status: task?.status ?? "pending",
    priority: task?.priority ?? "medium",
    etaDate: task?.eta_date ?? "",
    etaTime: task?.eta_time ?? "",
  };
  const [form, setForm] = useState(savedForm);

  // Update the task, or create a new one, then refresh the activities and close the dialog
  const saveMutation = useMutation({
    mutationFn: () => {
      const input = {
        title: form.title,
        description: form.description,
        status: form.status,
        priority: form.priority,
        etaDate: form.etaDate,
        etaTime: form.etaTime,
      };
      return task
        ? updateClientActivityTask(task.id, input)
        : createClientActivityTask(form.projectId, { ...input, raisedBy });
    },
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.ACTIVITIES });
      showToast("success", task ? "Task updated." : "Task created.");
      onClose();
    },
    onError: (error) => showToast("error", error.message || "Couldn't save the task."),
  });

  // Check the form, then save. Throws on failure, so the unsaved changes question stays open
  const save = async () => {
    const isComplete = form.projectId && form.title.trim() && form.etaDate && form.etaTime;
    if (!isComplete) {
      showToast("error", "Fill in the required fields.");
      throw new Error("A project, title, date and time are required.");
    }
    await saveMutation.mutateAsync();
  };

  const close = useUnsavedDialog({
    id: "activity-task-dialog",
    isDirty: JSON.stringify(form) !== JSON.stringify(savedForm),
    isCreate: !task,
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
