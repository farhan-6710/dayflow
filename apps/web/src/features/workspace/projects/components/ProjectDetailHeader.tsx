import { CircleOff, Pencil, RotateCcw, Trash2 } from "lucide-react";
import { Link } from "react-router";

import { buildClientPath } from "@/app/constants/workspaceRoutes";
import { PageHeader } from "@/shared/components/PageHeader";
import { ProjectChip } from "@/shared/components/ProjectChip";
import { RowActionsMenu } from "@/shared/components/RowActionsMenu";
import { StatusPill } from "@/shared/components/StatusPill";
import type { Project } from "@/shared/types/types";
import { Button } from "@/shared/ui/button";

type ProjectDetailHeaderProps = {
  project: Project;
  updatedLabel: string;
  updatingStatus: boolean;
  onEdit: () => void;
  onToggleActive: () => void;
  onDelete: () => void;
};

/** Project name, status, client and dates, with Edit (or Mark active) and the row menu. */
export function ProjectDetailHeader({
  project,
  updatedLabel,
  updatingStatus,
  onEdit,
  onToggleActive,
  onDelete,
}: ProjectDetailHeaderProps) {
  return (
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
          <span>Updated {updatedLabel}</span>
        </span>
      }
      actions={
        <>
          {project.is_active ? (
            <Button variant="outline" size="lg" onClick={onEdit}>
              <Pencil aria-hidden="true" />
              Edit Project
            </Button>
          ) : (
            <Button variant="outline" size="lg" disabled={updatingStatus} onClick={onToggleActive}>
              <RotateCcw aria-hidden="true" />
              Mark active
            </Button>
          )}
          <RowActionsMenu
            label={`More actions for ${project.name}`}
            actions={[
              ...(project.is_active ? [{ label: "Mark inactive", icon: CircleOff, onSelect: onToggleActive }] : []),
              { label: "Delete", icon: Trash2, destructive: true, onSelect: onDelete },
            ]}
          />
        </>
      }
    />
  );
}
