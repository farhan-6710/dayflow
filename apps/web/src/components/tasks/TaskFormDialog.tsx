import { useState, type FormEvent } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";

import FormDialog from "@/components/shared/FormDialog";
import TaskFormFields from "@/components/tasks/TaskFormFields";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { DEFAULT_TIME } from "@/constants/shared/times";
import { useAuth } from "@/hooks/auth/useAuth";
import { useUnsavedDialog } from "@/hooks/unsaved-changes/useUnsavedDialog";
import { createTask, updateTask } from "@/services/tasks/tasksService";
import type { Task, TaskForm } from "@/types/tasks/task";
import { showToast } from "@/utils/shared/showToast";

type TaskFormDialogProps = {
  /** Null adds a new task */
  task: Task | null;
  /** For a new task */
  defaultDate: string;
  defaultTime?: string;
  onClose: () => void;
  onDelete: (task: Task) => void;
};

export default function TaskFormDialog({
  task,
  defaultDate,
  defaultTime = DEFAULT_TIME,
  onClose,
  onDelete,
}: TaskFormDialogProps) {
  const { user } = useAuth();
  const queryClient = useQueryClient();

  // The form starts from the saved task, or the defaults for a new one
  const savedForm: TaskForm = {
    title: task?.title ?? "",
    description: task?.description ?? "",
    priority: task?.priority ?? "medium",
    status: task?.status ?? "todo",
    dueDate: task ? (task.due_date ?? "") : defaultDate,
    dueTime: task ? (task.due_time ?? "") : defaultTime,
  };
  const [form, setForm] = useState(savedForm);

  // Update the task, or create a new one, then refresh the calendar and close the dialog
  const saveMutation = useMutation({
    mutationFn: () => {
      const input = {
        title: form.title.trim(),
        description: form.description.trim() || null,
        priority: form.priority,
        status: form.status,
        due_date: form.dueDate || null,
        due_time: form.dueDate ? form.dueTime || null : null, // a time needs a date
      };
      return task ? updateTask(task.id, input) : createTask(user?.id ?? "", input);
    },
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.TASKS });
      showToast("success", task ? "Task updated." : "Task added.");
      onClose();
    },
    onError: () => showToast("error", "Couldn't save the task. Please try again."),
  });

  // Check the form, then save. Throws on failure, so the unsaved changes question stays open
  const save = async () => {
    if (!form.title.trim()) {
      showToast("error", "Fill in the required fields.");
      throw new Error("The title is required.");
    }
    await saveMutation.mutateAsync();
  };

  const close = useUnsavedDialog({
    id: "task-form-dialog",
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
