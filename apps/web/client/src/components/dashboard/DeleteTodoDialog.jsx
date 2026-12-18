import { useMutation, useQueryClient } from "@tanstack/react-query";

import ConfirmationModal from "@/components/shared/ConfirmationModal";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { deleteTodo } from "@/services/dashboard/todosService";
import { showToast } from "@/utils/shared/showToast";

export default function DeleteTodoDialog({ todo, onClose }) {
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
