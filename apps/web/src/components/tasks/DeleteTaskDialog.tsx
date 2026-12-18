import { useMutation, useQueryClient } from "@tanstack/react-query";

import ConfirmationModal from "@/components/shared/ConfirmationModal";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { deleteTask } from "@/services/tasks/tasksService";
import type { Task } from "@/types/tasks/task";
import { showToast } from "@/utils/shared/showToast";

type DeleteTaskDialogProps = {
  task: Task;
  onClose: () => void;
};

export default function DeleteTaskDialog({ task, onClose }: DeleteTaskDialogProps) {
  const queryClient = useQueryClient();

  // Delete the task, then refresh the list and close the dialog
  const deleteMutation = useMutation({
    mutationFn: () => deleteTask(task.id),
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.TASKS });
      showToast("success", "Task deleted.");
      onClose();
    },
    onError: () => showToast("error", "Couldn't delete the task. Please try again."),
  });

  return (
    <ConfirmationModal
      title={`Delete "${task.title}"?`}
      description="The task will be permanently removed."
      confirmLabel="Delete task"
      loading={deleteMutation.isPending}
      onConfirm={() => deleteMutation.mutate()}
      onClose={onClose}
    />
  );
}
