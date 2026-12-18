import { useMutation, useQueryClient } from "@tanstack/react-query";

import ConfirmationModal from "@/components/shared/ConfirmationModal";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { deleteClient } from "@/services/clients/clientsService";
import type { Client } from "@/types/clients/client";
import { showToast } from "@/utils/shared/showToast";

type DeleteClientDialogProps = {
  client: Client;
  onClose: () => void;
  /** The client's own page leaves once it is gone */
  onDeleted?: () => void;
};

export default function DeleteClientDialog({ client, onClose, onDeleted }: DeleteClientDialogProps) {
  const queryClient = useQueryClient();

  // Delete the client, then refresh the list and close the dialog
  const deleteMutation = useMutation({
    mutationFn: () => deleteClient(client.id),
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.CLIENTS_OF_USER(client.owner_user_id) });
      showToast("success", "Client deleted.");
      onClose();
      onDeleted?.();
    },
    onError: () => showToast("error", "Couldn't delete the client. Please try again."),
  });

  return (
    <ConfirmationModal
      title={`Delete ${client.company_name}?`}
      description="Their conversation is deleted and their projects become personal. They lose portal access. This can't be undone."
      confirmLabel="Delete client"
      loading={deleteMutation.isPending}
      onConfirm={() => deleteMutation.mutate()}
      onClose={onClose}
    />
  );
}
