import { useMutation, useQueryClient } from "@tanstack/react-query";

import ConfirmationModal from "@/components/shared/ConfirmationModal";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { deleteProject } from "@/services/projects/projectsService";
import { showToast } from "@/utils/shared/showToast";

// onDeleted: the project's own page leaves once it is gone
export default function DeleteProjectDialog({ project, onClose, onDeleted }) {
  const queryClient = useQueryClient();

  // Delete the project, then refresh the list and close the dialog
  const deleteMutation = useMutation({
    mutationFn: () => deleteProject(project.id),
    onSuccess: () => {
      // exact: only the list. The deleted project's own page must not load it again
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.PROJECTS, exact: true });
      showToast("success", "Project deleted.");
      onClose();
      onDeleted?.();
    },
    onError: () => showToast("error", "Couldn't delete the project. Please try again."),
  });

  return (
    <ConfirmationModal
      title={`Delete ${project.name}?`}
      description="This also deletes its notes, links and client activities, and can't be undone."
      confirmLabel="Delete project"
      loading={deleteMutation.isPending}
      onConfirm={() => deleteMutation.mutate()}
      onClose={onClose}
    />
  );
}
