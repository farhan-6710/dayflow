import { useMutation, useQueryClient } from "@tanstack/react-query";

import ConfirmationModal from "@/components/shared/ConfirmationModal";
import { showToast } from "@/utils/shared/showToast";

// Asks before a link is deleted
export default function DeleteReferenceLinkDialog({
  link,
  ownerLabel,
  queryKey,
  deleteLink,
  onClose,
}) {
  const queryClient = useQueryClient();

  // Delete the link, then refresh the list and close the dialog
  const deleteMutation = useMutation({
    mutationFn: () => deleteLink(link.id),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey });
      showToast("success", "Link deleted.");
      onClose();
    },
    onError: (error) => showToast("error", error.message),
  });

  return (
    <ConfirmationModal
      title="Delete this link?"
      description={`"${link.label?.trim() || link.url}" will be removed from this ${ownerLabel}.`}
      confirmLabel="Delete link"
      loading={deleteMutation.isPending}
      onConfirm={() => deleteMutation.mutate()}
      onClose={onClose}
    />
  );
}
