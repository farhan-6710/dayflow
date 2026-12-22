import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { CircleOff, Pencil, RotateCcw, Trash2 } from "lucide-react";
import { useNavigate } from "react-router";
import { AnimatePresence } from "framer-motion";

import ProjectSummary from "@/components/projects/ProjectSummary";
import { BannerWaves } from "@/components/shared/BackgroundArt";
import ProjectChip from "@/components/shared/ProjectChip";
import FadeIn from "@/components/shared/FadeIn";
import RowActionsMenu from "@/components/shared/RowActionsMenu";
import ActiveStatusBadge from "@/components/shared/ActiveStatusBadge";
import { Button } from "@/components/ui/button";
import { WORKSPACE_PROJECTS_MANAGEMENT_PATH } from "@/constants/routes/workspaceRoutes";
import DeleteProjectDialog from "@/components/projects/DeleteProjectDialog";
import ProjectFormDialog from "@/components/projects/ProjectFormDialog";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { cn } from "@/lib/utils";
import { updateProjectStatus } from "@/services/projects/projectsService";
import { showToast } from "@/utils/shared/showToast";

// The project's main card: name and status, the actions that change it, then its facts
export default function ProjectDetailsPanel({ project, notesCount, linksCount }) {
  const navigate = useNavigate();
  const queryClient = useQueryClient();

  const [editOpen, setEditOpen] = useState(false);
  const [deleteOpen, setDeleteOpen] = useState(false);

  // Mark the project active or inactive, then refresh it
  const statusMutation = useMutation({
    mutationFn: () => updateProjectStatus(project.id, { is_active: !project.is_active }),
    onSuccess: (updated) => {
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.PROJECTS });
      showToast("success", updated.is_active ? "Project marked active." : "Project marked inactive.");
    },
    onError: (error) => showToast("error", error.message),
  });

  // Deleting from the edit dialog closes it and asks first
  const askToDelete = () => {
    setEditOpen(false);
    setDeleteOpen(true);
  };

  return (
    <>
      <FadeIn as="section" className={cn(panelClassName, "min-w-0 p-5 sm:p-6")}>
        <BannerWaves />
        <div className="flex flex-col gap-4 sm:flex-row sm:items-center">
          <div className="flex min-w-0 flex-1 items-center gap-4">
            <ProjectChip color={project.color_hex} className="size-14" />
            <div className="min-w-0">
              <h2 className="text-2xl leading-tight break-words sm:text-3xl">{project.name}</h2>
              <div className="mt-2 flex flex-wrap items-center gap-x-3 gap-y-1 text-sm text-muted-foreground">
                <ActiveStatusBadge active={project.is_active}>{project.is_active ? "Active" : "Inactive"}</ActiveStatusBadge>
                {project.project_for ? "Client project" : "Personal project"}
              </div>
            </div>
          </div>
          <div className="flex shrink-0 items-center gap-2">
            {project.is_active ? (
              <Button variant="outline" size="lg" onClick={() => setEditOpen(true)}>
                <Pencil aria-hidden="true" />
                Edit Project
              </Button>
            ) : (
              <Button variant="outline" size="lg" disabled={statusMutation.isPending} onClick={() => statusMutation.mutate()}>
                <RotateCcw aria-hidden="true" />
                Mark active
              </Button>
            )}
            <RowActionsMenu
              label={`More actions for ${project.name}`}
              isPending={statusMutation.isPending}
              actions={[
                ...(project.is_active
                  ? [{ label: "Mark inactive", icon: CircleOff, onSelect: () => statusMutation.mutate() }]
                  : []),
                { label: "Delete", icon: Trash2, destructive: true, onSelect: () => setDeleteOpen(true) },
              ]}
            />
          </div>
        </div>
        <ProjectSummary project={project} notesCount={notesCount} linksCount={linksCount} />
      </FadeIn>
      <AnimatePresence>
        {editOpen && (
          <ProjectFormDialog key="dialog" project={project} onClose={() => setEditOpen(false)} onDelete={askToDelete} />
        )}
      </AnimatePresence>
      <AnimatePresence>
        {deleteOpen && (
          <DeleteProjectDialog
            key="dialog"
            project={project}
            onClose={() => setDeleteOpen(false)}
            onDeleted={() => navigate(WORKSPACE_PROJECTS_MANAGEMENT_PATH)}
          />
        )}
      </AnimatePresence>
    </>
  );
}
