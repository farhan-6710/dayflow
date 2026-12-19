import { useMutation, useQueryClient } from "@tanstack/react-query";

import ConfirmationModal from "@/components/shared/ConfirmationModal";
import { deleteActivityMessage } from "@/services/client-activities/activityMessagesService";
import { hideMessage } from "@/utils/client-activities/chatCache";
import { showToast } from "@/utils/shared/showToast";

// Asks before a chat message is deleted
export default function DeleteActivityMessageDialog({ message, onClose, onDeleted }) {
  const queryClient = useQueryClient();

  // Delete the message, then take it out of the chat and close the dialog
  const deleteMutation = useMutation({
    mutationFn: () => deleteActivityMessage(message.id),
    onSuccess: () => {
      hideMessage(queryClient, message);
      showToast("success", "Message deleted.");
      onClose();
      onDeleted();
    },
    onError: (error) => showToast("error", error.message),
  });

  return (
    <ConfirmationModal
      title="Delete this message?"
      description="It disappears for both of you. This can't be undone."
      confirmLabel="Delete message"
      loading={deleteMutation.isPending}
      onConfirm={() => deleteMutation.mutate()}
      onClose={onClose}
    />
  );
}
