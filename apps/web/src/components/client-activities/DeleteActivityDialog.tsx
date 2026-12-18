import { useMutation, useQueryClient } from "@tanstack/react-query";

import ConfirmationModal from "@/components/shared/ConfirmationModal";
import { ACTIVITY_LABELS } from "@/constants/client-activities/activityOptions";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { deleteActivity } from "@/services/client-activities/clientActivitiesService";
import type { ActivityListRow } from "@/types/client-activities/activityRow";
import type { ClientActivityRaisedBy } from "@/types/client-activities/clientActivity";
import { showToast } from "@/utils/shared/showToast";

type DeleteActivityDialogProps = {
  row: ActivityListRow;
  raisedBy: ClientActivityRaisedBy;
  onClose: () => void;
};

export default function DeleteActivityDialog({ row, raisedBy, onClose }: DeleteActivityDialogProps) {
  const queryClient = useQueryClient();
  const { kind } = row.source;

  // Delete the activity, then refresh the activities and close the dialog
  const deleteMutation = useMutation({
    mutationFn: () => deleteActivity(kind, row.id),
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.ACTIVITIES });
      showToast("success", `${ACTIVITY_LABELS[kind].singular} deleted.`);
      onClose();
    },
    onError: () => showToast("error", `Couldn't delete the ${kind}. Please try again.`),
  });

  return (
    <ConfirmationModal
      title={`Delete "${row.title}"?`}
      description={`This removes it for you and your ${raisedBy === "client" ? "provider" : "client"}, and can't be undone.`}
      confirmLabel="Delete"
      loading={deleteMutation.isPending}
      onConfirm={() => deleteMutation.mutate()}
      onClose={onClose}
    />
  );
}
