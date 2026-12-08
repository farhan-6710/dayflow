import { format } from "date-fns";
import { CalendarPlus, CircleDot, Clock, Info, Users } from "lucide-react";

import { DetailsPanel } from "@/shared/components/DetailsPanel";
import { StatusPill } from "@/shared/components/StatusPill";
import type { Project } from "@/shared/types/types";

type ProjectDetailsPanelProps = {
  project: Project;
  updatedLabel: string;
};

/** The project's client, status and dates, first in the detail page's main column. */
export function ProjectDetailsPanel({ project, updatedLabel }: ProjectDetailsPanelProps) {
  return (
    <DetailsPanel
      icon={Info}
      title="Project Details"
      layout="split"
      rows={[
        { icon: Users, label: "Client", value: project.project_for_label },
        {
          icon: CircleDot,
          label: "Status",
          value: <StatusPill active={project.is_active}>{project.is_active ? "Active" : "Inactive"}</StatusPill>,
        },
        { icon: Clock, label: "Last Updated", value: updatedLabel },
        { icon: CalendarPlus, label: "Created", value: format(new Date(project.created_at), "MMM d, yyyy") },
      ]}
    />
  );
}
