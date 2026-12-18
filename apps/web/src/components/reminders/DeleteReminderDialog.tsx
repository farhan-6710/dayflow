import { useMutation, useQueryClient } from "@tanstack/react-query";

import ConfirmationModal from "@/components/shared/ConfirmationModal";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { deleteReminder } from "@/services/reminders/remindersService";
import type { Reminder } from "@/types/reminders/reminder";
import { showToast } from "@/utils/shared/showToast";

type DeleteReminderDialogProps = {
  reminder: Reminder;
  onClose: () => void;
};

export default function DeleteReminderDialog({ reminder, onClose }: DeleteReminderDialogProps) {
  const queryClient = useQueryClient();

  // Delete the reminder, then refresh the list and close the dialog
  const deleteMutation = useMutation({
    mutationFn: () => deleteReminder(reminder.id),
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.REMINDERS });
      showToast("success", "Reminder deleted.");
      onClose();
    },
    onError: () => showToast("error", "Couldn't delete the reminder. Please try again."),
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
