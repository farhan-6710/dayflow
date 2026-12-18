import { useState, type FormEvent } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";

import FormDialog from "@/components/shared/FormDialog";
import TextAreaField from "@/components/shared/TextAreaField";
import TextField from "@/components/shared/TextField";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { useUnsavedDialog } from "@/hooks/unsaved-changes/useUnsavedDialog";
import { createTodo, updateTodo } from "@/services/dashboard/todosService";
import type { Todo } from "@/types/dashboard/todo";
import { showToast } from "@/utils/shared/showToast";

type TodoFormDialogProps = {
  /** Null adds a new todo */
  todo: Todo | null;
  onClose: () => void;
  onDelete: (todo: Todo) => void;
};

export default function TodoFormDialog({ todo, onClose, onDelete }: TodoFormDialogProps) {
  const { user } = useAuth();
  const queryClient = useQueryClient();

  // The form starts from the saved todo, or empty for a new one
  const savedForm = {
    title: todo?.title ?? "",
    description: todo?.description ?? "",
  };
  const [form, setForm] = useState(savedForm);

  // Update the todo, or create a new one, then refresh the list and close the dialog
  const saveMutation = useMutation({
    mutationFn: () => {
      const input = { title: form.title.trim(), description: form.description.trim() || null };
      return todo ? updateTodo(todo.id, input) : createTodo(user?.id ?? "", input);
    },
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.TODOS });
      showToast("success", todo ? "Todo updated." : "Todo added.");
      onClose();
    },
    onError: () => showToast("error", "Couldn't save the todo. Please try again."),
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
    id: "todo-form-dialog",
    isDirty: JSON.stringify(form) !== JSON.stringify(savedForm),
    isCreate: !todo,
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
      title={todo ? "Edit todo" : "New todo"}
      description="A quick item for your list, with no date attached."
      submitLabel={todo ? "Save todo" : "Add todo"}
      saving={saveMutation.isPending}
      onClose={close}
      onSubmit={onSubmit}
      onDelete={todo ? () => onDelete(todo) : undefined}
    >
      <TextField
        id="todo-title"
        label="Title"
        value={form.title}
        onChange={(title) => setForm({ ...form, title })}
        disabled={saveMutation.isPending}
        required
      />
      <TextAreaField
        id="todo-description"
        label="Details (optional)"
        value={form.description}
        onChange={(description) => setForm({ ...form, description })}
        disabled={saveMutation.isPending}
      />
    </FormDialog>
  );
}
