import { useMutation, useQueryClient } from "@tanstack/react-query";

import ConfirmationModal from "@/components/shared/ConfirmationModal";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { deleteClientMessage } from "@/services/clients/clientMessagesService";
import { showToast } from "@/utils/shared/showToast";

// Asks before a private note is deleted
export default function DeleteChatMessageDialog({ message, onClose, onDeleted }) {
  const queryClient = useQueryClient();

  // Delete the note, then refresh the list and close the dialog
  const deleteMutation = useMutation({
    mutationFn: () => deleteClientMessage(message.id),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.CLIENT_MESSAGES(message.client_id) });
      showToast("success", "Note deleted.");
      onClose();
      onDeleted();
    },
    onError: (error) => showToast("error", error.message),
  });

  return (
    <ConfirmationModal
      title="Delete this note?"
      description="This can't be undone."
      confirmLabel="Delete note"
      loading={deleteMutation.isPending}
      onConfirm={() => deleteMutation.mutate()}
      onClose={onClose}
    />
  );
}
