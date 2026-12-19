import { useMutation, useQueryClient } from "@tanstack/react-query";
import { CircleOff, Pencil, RotateCcw, Trash2 } from "lucide-react";

import DirectoryTableRow from "@/components/shared/DirectoryTableRow";
import DragHandle from "@/components/shared/DragHandle";
import ProjectChip from "@/components/shared/ProjectChip";
import RowActionsMenu from "@/components/shared/RowActionsMenu";
import StatusPill from "@/components/shared/StatusPill";
import { PROJECTS_GRID_CLASS } from "@/constants/projects/directory";
import { buildProjectPath } from "@/constants/routes/workspaceRoutes";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useSortableRow } from "@/hooks/shared/useSortableRow";
import { cn } from "@/lib/utils";
import { updateProjectStatus } from "@/services/projects/projectsService";
import { showToast } from "@/utils/shared/showToast";

// position: the row number, which counts across pages
export default function ProjectsTableRow({ project, position, onEdit, onDelete }) {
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
    <DirectoryTableRow
      ref={setNodeRef}
      style={style}
      to={buildProjectPath(project.id)}
      label={`Open ${project.name}`}
      className={cn(
        "grid grid-cols-[2.5rem_1fr_2.5rem] items-center gap-x-2 gap-y-1 px-3 md:gap-x-4",
        PROJECTS_GRID_CLASS,
        isDragging && "z-10 opacity-70",
      )}
    >
      <DragHandle label={`Reorder ${project.name}`} handleProps={handleProps} />
      <div className="flex min-w-0 items-center gap-3">
        <span className="w-6 shrink-0 text-right text-sm tabular-nums">{position}.</span>
        <ProjectChip name={project.name} color={project.color_hex} />
        <span className="truncate">{project.name}</span>
      </div>
      <div className="col-start-3 row-start-1 md:hidden">
        <RowActionsMenu label={`Actions for ${project.name}`} actions={actions} isPending={statusMutation.isPending} />
      </div>
      <p className="col-start-2 truncate text-sm text-muted-foreground md:col-start-auto">
        {project.project_for_label}
      </p>
      <div className="col-start-2 md:col-start-auto">
        <StatusPill active={project.is_active}>{project.is_active ? "Active" : "Inactive"}</StatusPill>
      </div>
      <div className="hidden md:flex md:justify-end">
        <RowActionsMenu label={`Actions for ${project.name}`} actions={actions} isPending={statusMutation.isPending} />
      </div>
    </DirectoryTableRow>
  );
}
