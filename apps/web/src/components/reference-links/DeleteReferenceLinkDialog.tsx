import { useMutation, useQueryClient, type QueryKey } from "@tanstack/react-query";

import ConfirmationModal from "@/components/shared/ConfirmationModal";
import type { ReferenceLink } from "@/types/reference-links/referenceLink";
import { showToast } from "@/utils/shared/showToast";

type DeleteReferenceLinkDialogProps = {
  link: ReferenceLink;
  ownerLabel: string;
  queryKey: QueryKey;
  deleteLink: (linkId: string) => Promise<void>;
  onClose: () => void;
};

export default function DeleteReferenceLinkDialog({
  link,
  ownerLabel,
  queryKey,
  deleteLink,
  onClose,
}: DeleteReferenceLinkDialogProps) {
  const queryClient = useQueryClient();

  // Delete the link, then refresh the list and close the dialog
  const deleteMutation = useMutation({
    mutationFn: () => deleteLink(link.id),
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey });
      showToast("success", "Link deleted.");
      onClose();
    },
    onError: () => showToast("error", "Couldn't delete the link. Please try again."),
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
