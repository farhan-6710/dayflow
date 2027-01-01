import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";

import FormDialog from "@/components/shared/FormDialog";
import TextAreaField from "@/components/shared/TextAreaField";
import TextField from "@/components/shared/TextField";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useCloseFormDialog } from "@/hooks/unsaved-changes/useCloseFormDialog";
import { createTodo, updateTodo } from "@/services/dashboard/todosService";
import { showToast } from "@/utils/shared/showToast";

// todo: null adds a new todo
export default function TodoFormDialog({ todo, onClose, onDelete }) {
  const queryClient = useQueryClient();

  // The form starts from the saved todo, or empty for a new one
  const savedForm = {
    title: todo?.title ?? "",
    description: todo?.description ?? "",
  };
  const [form, setForm] = useState(savedForm);

  // Check the form. Update the todo, or create a new one, then refresh the list and close the dialog
  const saveMutation = useMutation({
    mutationFn: () => {
      if (!form.title.trim()) {
        throw new Error("Fill in the required fields.");
      }

      const todoToSave = { title: form.title.trim(), description: form.description.trim() || null };
      return todo ? updateTodo(todo.id, todoToSave) : createTodo(todoToSave);
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.TODOS });
      showToast("success", todo ? "Todo updated." : "Todo added.");
      onClose();
    },
    onError: (error) => showToast("error", error.message),
  });

  const close = useCloseFormDialog({
    id: "todo-form-dialog",
    hasUnsavedChanges: JSON.stringify(form) !== JSON.stringify(savedForm),
    isCreate: !todo,
    onSave: saveMutation.mutateAsync,
    onClose,
  });

  const onSubmit = (event) => {
    event.preventDefault();
    saveMutation.mutate();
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
