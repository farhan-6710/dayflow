import { useMutation, useQueryClient } from "@tanstack/react-query";

import ConfirmationModal from "@/components/shared/ConfirmationModal";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { deleteProject } from "@/services/projects/projectsService";
import type { Project } from "@/types/projects/project";
import { showToast } from "@/utils/shared/showToast";

type DeleteProjectDialogProps = {
  project: Project;
  onClose: () => void;
  /** The project's own page leaves once it is gone */
  onDeleted?: () => void;
};

export default function DeleteProjectDialog({ project, onClose, onDeleted }: DeleteProjectDialogProps) {
  const queryClient = useQueryClient();

  // Delete the project, then refresh the list and close the dialog
  const deleteMutation = useMutation({
    mutationFn: () => deleteProject(project.id),
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.PROJECTS_OF_USER(project.user_id) });
      showToast("success", "Project deleted.");
      onClose();
      onDeleted?.();
    },
    onError: () => showToast("error", "Couldn't delete the project. Please try again."),
  });

  return (
    <ConfirmationModal
      title={`Delete ${project.name}?`}
      description="This also deletes all of its notes, and can't be undone."
      confirmLabel="Delete project"
      loading={deleteMutation.isPending}
      onConfirm={() => deleteMutation.mutate()}
      onClose={onClose}
    />
  );
}
