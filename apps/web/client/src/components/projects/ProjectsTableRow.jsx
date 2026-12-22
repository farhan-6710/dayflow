import { useMutation, useQueryClient } from "@tanstack/react-query";
import { CircleOff, Pencil, RotateCcw, Trash2 } from "lucide-react";

import DataTableRow from "@/components/shared/DataTableRow";
import DragHandle from "@/components/shared/DragHandle";
import ProjectChip from "@/components/shared/ProjectChip";
import RowActionsMenu from "@/components/shared/RowActionsMenu";
import ActiveStatusBadge from "@/components/shared/ActiveStatusBadge";
import { buildProjectPath } from "@/constants/routes/workspaceRoutes";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useSortableRow } from "@/hooks/shared/useSortableRow";
import { cn } from "@/lib/utils";
import { updateProjectStatus } from "@/services/projects/projectsService";
import { showToast } from "@/utils/shared/showToast";

// One project: its colour, name, client and status, with the row menu
export default function ProjectsTableRow({ project, onEdit, onDelete }) {
  const queryClient = useQueryClient();
  const { setNodeRef, style, handleProps, isDragging } = useSortableRow(project.id);

  // Mark the project active or inactive, then refresh the projects
  const statusMutation = useMutation({
    mutationFn: () => updateProjectStatus(project.id, { is_active: !project.is_active }),
    onSuccess: (updated) => {
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.PROJECTS });
      showToast("success", updated.is_active ? "Project marked active." : "Project marked inactive.");
    },
    onError: (error) => showToast("error", error.message),
  });

  // An inactive project can't be edited until it is active again
  const deleteAction = { label: "Delete", icon: Trash2, destructive: true, onSelect: () => onDelete(project) };
  const actions = project.is_active
    ? [
        { label: "Edit", icon: Pencil, onSelect: () => onEdit(project) },
        { label: "Mark inactive", icon: CircleOff, onSelect: () => statusMutation.mutate() },
        deleteAction,
      ]
    : [{ label: "Mark active", icon: RotateCcw, onSelect: () => statusMutation.mutate() }, deleteAction];

  return (
    <DataTableRow
      ref={setNodeRef}
      style={style}
      to={buildProjectPath(project.id)}
      label={`Open ${project.name}`}
      className={cn(
        "flex items-center gap-3 px-1 md:py-2.5",
        isDragging && "z-10 bg-card opacity-70",
      )}
    >
      <DragHandle label={`Reorder ${project.name}`} handleProps={handleProps} />
      <ProjectChip color={project.color_hex} className="size-10" />
      <div className="min-w-0 flex-1">
        <p className="truncate">{project.name}</p>
        <p className="truncate text-sm text-muted-foreground">
          {project.project_for_label}
          {/* No room for the status chip on phones */}
          {!project.is_active && <span className="sm:hidden"> · Inactive</span>}
        </p>
      </div>
      <div className="hidden sm:block">
        <ActiveStatusBadge active={project.is_active}>{project.is_active ? "Active" : "Inactive"}</ActiveStatusBadge>
      </div>
      <RowActionsMenu label={`Actions for ${project.name}`} actions={actions} isPending={statusMutation.isPending} />
    </DataTableRow>
  );
}
