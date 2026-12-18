import { useMutation, useQueryClient } from "@tanstack/react-query";

import ConfirmationModal from "@/components/shared/ConfirmationModal";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { deleteTodo } from "@/services/dashboard/todosService";
import type { Todo } from "@/types/dashboard/todo";
import { showToast } from "@/utils/shared/showToast";

type DeleteTodoDialogProps = {
  todo: Todo;
  onClose: () => void;
};

export default function DeleteTodoDialog({ todo, onClose }: DeleteTodoDialogProps) {
  const queryClient = useQueryClient();

  // Delete the todo, then refresh the list and close the dialog
  const deleteMutation = useMutation({
    mutationFn: () => deleteTodo(todo.id),
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.TODOS });
      showToast("success", "Todo deleted.");
      onClose();
    },
    onError: () => showToast("error", "Couldn't delete the todo. Please try again."),
  });

  return (
    <ConfirmationModal
      title={`Delete "${todo.title}"?`}
      description="This can't be undone."
      confirmLabel="Delete todo"
      loading={deleteMutation.isPending}
      onConfirm={() => deleteMutation.mutate()}
      onClose={onClose}
    />
  );
}
