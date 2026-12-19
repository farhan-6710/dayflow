import { useMutation, useQueryClient } from "@tanstack/react-query";

import ConfirmationModal from "@/components/shared/ConfirmationModal";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { deleteReminder } from "@/services/reminders/remindersService";
import { showToast } from "@/utils/shared/showToast";

// Asks before a reminder is deleted
export default function DeleteReminderDialog({ reminder, onClose }) {
  const queryClient = useQueryClient();

  // Delete the reminder, then refresh the list and close the dialog
  const deleteMutation = useMutation({
    mutationFn: () => deleteReminder(reminder.id),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.REMINDERS });
      showToast("success", "Reminder deleted.");
      onClose();
    },
    onError: (error) => showToast("error", error.message),
  });

  return (
    <ConfirmationModal
      title={`Delete "${reminder.title}"?`}
      description="It will stop repeating on all its days. This can't be undone."
      confirmLabel="Delete reminder"
      loading={deleteMutation.isPending}
      onConfirm={() => deleteMutation.mutate()}
      onClose={onClose}
    />
  );
}
