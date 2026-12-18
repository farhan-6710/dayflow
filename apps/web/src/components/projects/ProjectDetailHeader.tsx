import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { format } from "date-fns";
import { CircleOff, Pencil, RotateCcw, Trash2 } from "lucide-react";
import { Link, useNavigate } from "react-router";
import { AnimatePresence } from "framer-motion";

import PageHeader from "@/components/shared/PageHeader";
import ProjectChip from "@/components/shared/ProjectChip";
import RowActionsMenu from "@/components/shared/RowActionsMenu";
import StatusPill from "@/components/shared/StatusPill";
import { Button } from "@/components/ui/button";
import { buildClientPath, WORKSPACE_PROJECTS_MANAGEMENT_PATH } from "@/constants/routes/workspaceRoutes";
import DeleteProjectDialog from "@/components/projects/DeleteProjectDialog";
import ProjectFormDialog from "@/components/projects/ProjectFormDialog";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { updateProject } from "@/services/projects/projectsService";
import { showToast } from "@/utils/shared/showToast";
import type { Project } from "@/types/projects/project";

// Project name, status, client and dates, with the actions that change the project
export default function ProjectDetailHeader({ project }: { project: Project }) {
  const navigate = useNavigate();
  const queryClient = useQueryClient();

  const [editOpen, setEditOpen] = useState(false);
  const [deleteOpen, setDeleteOpen] = useState(false);

  // Mark the project active or inactive, then refresh it
  const statusMutation = useMutation({
    mutationFn: () => updateProject(project.id, { is_active: !project.is_active }),
    onSuccess: (updated) => {
      void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.PROJECTS });
      showToast("success", updated.is_active ? "Project marked active." : "Project marked inactive.");
    },
    onError: () => showToast("error", "Couldn't update the project status. Please try again."),
  });

  // Deleting from the edit dialog closes it and asks first
  const askToDelete = () => {
    setEditOpen(false);
    setDeleteOpen(true);
  };

  return (
    <>
      <PageHeader
        leading={<ProjectChip name={project.name} color={project.color_hex} className="size-14 rounded-xl text-xl" />}
        heading={<span className="break-words">{project.name}</span>}
        description={
          <span className="flex flex-wrap items-center gap-x-3 gap-y-1 text-sm">
            <StatusPill active={project.is_active}>{project.is_active ? "Active" : "Inactive"}</StatusPill>
            {project.project_for ? (
              <Link to={buildClientPath(project.project_for)} className="underline underline-offset-4 hover:text-foreground">
                For {project.project_for_label}
              </Link>
            ) : (
              <span>For {project.project_for_label}</span>
            )}
            <span>Updated {format(new Date(project.updated_at), "MMM d, yyyy")}</span>
          </span>
        }
        actions={
          <>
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
              actions={[
                ...(project.is_active
                  ? [{ label: "Mark inactive", icon: CircleOff, onSelect: () => statusMutation.mutate() }]
                  : []),
                { label: "Delete", icon: Trash2, destructive: true, onSelect: () => setDeleteOpen(true) },
              ]}
            />
          </>
        }
      />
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
            onDeleted={() => void navigate(WORKSPACE_PROJECTS_MANAGEMENT_PATH)}
          />
        )}
      </AnimatePresence>
    </>
  );
}
