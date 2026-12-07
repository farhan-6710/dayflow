import { useState } from "react";
import { useNavigate } from "react-router";

import { WORKSPACE_PROJECTS_MANAGEMENT_PATH } from "@/app/constants/workspaceRoutes";
import { deleteProject, updateProject } from "@/services/projectsService";
import type { Project } from "@/shared/types/types";
import { showToast } from "@/shared/utils/showToast";

/** Mark a project active or inactive, and delete it (then return to the list). */
export function useProjectStatusActions(project: Project | null, onUpdated: (project: Project) => void) {
  const navigate = useNavigate();
  const [deleteOpen, setDeleteOpen] = useState(false);
  const [deleting, setDeleting] = useState(false);
  const [updatingStatus, setUpdatingStatus] = useState(false);

  async function toggleActive() {
    if (!project) {
      return;
    }
    setUpdatingStatus(true);
    try {
      const updated = await updateProject(project.id, { is_active: !project.is_active });
      onUpdated(updated);
      showToast("success", updated.is_active ? "Project marked active." : "Project marked inactive.");
    } catch (toggleError) {
      console.error("Failed to update project status:", toggleError);
      showToast("error", "Couldn't update the project status. Please try again.");
    } finally {
      setUpdatingStatus(false);
    }
  }

  async function confirmDelete() {
    if (!project) {
      return;
    }
    setDeleting(true);
    try {
      await deleteProject(project.id);
      showToast("success", "Project deleted.");
      void navigate(WORKSPACE_PROJECTS_MANAGEMENT_PATH);
    } catch (deleteError) {
      console.error("Failed to delete project:", deleteError);
      showToast("error", "Couldn't delete the project. Please try again.");
    } finally {
      setDeleting(false);
    }
  }

  return { deleteOpen, setDeleteOpen, deleting, updatingStatus, toggleActive, confirmDelete };
}
