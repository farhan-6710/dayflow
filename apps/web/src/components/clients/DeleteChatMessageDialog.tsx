import { useMutation, useQueryClient } from "@tanstack/react-query";

import ConfirmationModal from "@/components/shared/ConfirmationModal";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { deleteWorkspaceClientChatMessage } from "@/services/clients/clientChatMessagesService";
import type { ClientChatMessage } from "@/types/clients/clientChatMessage";
import { showToast } from "@/utils/shared/showToast";

type DeleteChatMessageDialogProps = {
  message: ClientChatMessage;
  onClose: () => void;
  onDeleted: () => void;
};

export default function DeleteChatMessageDialog({ message, onClose, onDeleted }: DeleteChatMessageDialogProps) {
  const queryClient = useQueryClient();

  // Delete the message, then refresh the conversation and close the dialog
  const deleteMutation = useMutation({
    mutationFn: () => deleteWorkspaceClientChatMessage(message.id),
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.CLIENT_MESSAGES(message.client_id) });
      showToast("success", "Message deleted.");
      onClose();
      onDeleted();
    },
    onError: () => showToast("error", "Couldn't delete that message. Please try again."),
  });

  return (
    <ConfirmationModal
      title="Delete this message?"
      description="It will be removed from the conversation. This can't be undone."
      confirmLabel="Delete message"
      loading={deleteMutation.isPending}
      onConfirm={() => deleteMutation.mutate()}
      onClose={onClose}
    />
  );
}
