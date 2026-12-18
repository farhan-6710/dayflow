import { useMutation, useQueryClient } from "@tanstack/react-query";

import ConfirmationModal from "@/components/shared/ConfirmationModal";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { deleteClient } from "@/services/clients/clientsService";
import { showToast } from "@/utils/shared/showToast";

// onDeleted: the client's own page leaves once it is gone
export default function DeleteClientDialog({ client, onClose, onDeleted }) {
  const queryClient = useQueryClient();

  // Delete the client, then refresh the list and close the dialog
  const deleteMutation = useMutation({
    mutationFn: () => deleteClient(client.id),
    onSuccess: () => {
      // exact: only the list. The deleted client's own page must not load it again
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.CLIENTS, exact: true });
      showToast("success", "Client deleted.");
      onClose();
      onDeleted?.();
    },
    onError: () => showToast("error", "Couldn't delete the client. Please try again."),
  });

  return (
    <ConfirmationModal
      title={`Delete ${client.company_name}?`}
      description="Your private notes about them are deleted and their projects become personal. They lose portal access. This can't be undone."
      confirmLabel="Delete client"
      loading={deleteMutation.isPending}
      onConfirm={() => deleteMutation.mutate()}
      onClose={onClose}
    />
  );
}
