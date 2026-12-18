import { format } from "date-fns";
import { Plus } from "lucide-react";
import { Link } from "react-router";

import PageHeader from "@/components/shared/PageHeader";
import ProjectChip from "@/components/shared/ProjectChip";
import StatusPill from "@/components/shared/StatusPill";
import { Button } from "@/components/ui/button";
import { buildProjectNotePath } from "@/constants/routes/workspaceRoutes";
import type { Note } from "@/types/notes/note";
import type { Project } from "@/types/projects/project";

type NotePageHeaderProps = {
  heading: string;
  project: Project;
  /** Null while writing a new note */
  note: Note | null;
};

export default function NotePageHeader({ heading, project, note }: NotePageHeaderProps) {
  return (
    <PageHeader
      leading={<ProjectChip name={project.name} color={project.color_hex} className="size-14 rounded-xl text-xl" />}
      heading={heading}
      description={
        <span className="flex flex-wrap items-center gap-x-3 gap-y-1 text-sm">
          <StatusPill active={project.is_active}>{project.is_active ? "Active" : "Inactive"}</StatusPill>
          <span>in {project.project_for_label}</span>
          {note && <span>Last updated {format(new Date(note.updated_at), "MMM d, yyyy")}</span>}
        </span>
      }
      actions={
        note &&
        project.is_active && (
          <Button asChild variant="outline" size="lg">
            <Link to={buildProjectNotePath(project.id, "new")}>
              <Plus aria-hidden="true" />
              New Note
            </Link>
          </Button>
        )
      }
    />
  );
}
