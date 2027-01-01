import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";

import FormDialog from "@/components/shared/FormDialog";
import TaskFormFields from "@/components/tasks/TaskFormFields";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { DEFAULT_TIME } from "@/constants/shared/times";
import { useCloseFormDialog } from "@/hooks/unsaved-changes/useCloseFormDialog";
import { createTask, updateTask } from "@/services/tasks/tasksService";
import { showToast } from "@/utils/shared/showToast";

// task: null adds a new task
// defaultDate, defaultProjectId: for a new task
export default function TaskFormDialog({
  task,
  defaultDate,
  defaultTime = DEFAULT_TIME,
  defaultProjectId = "",
  onClose,
  onDelete,
}) {
  const queryClient = useQueryClient();

  // The form starts from the saved task, or the defaults for a new one
  const savedForm = {
    title: task?.title ?? "",
    description: task?.description ?? "",
    priority: task?.priority ?? "medium",
    status: task?.status ?? "todo",
    dueDate: task ? (task.due_date ?? "") : defaultDate,
    dueTime: task ? (task.due_time ?? "") : defaultTime,
    projectId: task ? (task.project_id ?? "") : defaultProjectId,
  };
  const [form, setForm] = useState(savedForm);

  // Check the form. Update the task, or create a new one, then refresh the calendar and close the dialog
  const saveMutation = useMutation({
    mutationFn: () => {
      if (!form.title.trim()) {
        throw new Error("Fill in the required fields.");
      }

      const taskToSave = {
        title: form.title.trim(),
        description: form.description.trim() || null,
        priority: form.priority,
        status: form.status,
        due_date: form.dueDate || null,
        due_time: form.dueDate ? form.dueTime || null : null, // a time needs a date
        project_id: form.projectId || null,
      };
      return task ? updateTask(task.id, taskToSave) : createTask(taskToSave);
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.TASKS });
      showToast("success", task ? "Task updated." : "Task added.");
      onClose();
    },
    onError: (error) => showToast("error", error.message),
  });

  const close = useCloseFormDialog({
    id: "task-form-dialog",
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
      description="Something to get done, on a day and time if you like."
      submitLabel={task ? "Save task" : "Add task"}
      saving={saveMutation.isPending}
      onClose={close}
      onSubmit={onSubmit}
      onDelete={task ? () => onDelete(task) : undefined}
    >
      <TaskFormFields form={form} onChange={setForm} disabled={saveMutation.isPending} />
    </FormDialog>
  );
}
