import { format } from "date-fns";
import { CalendarPlus, CircleDot, Clock, Info, Users } from "lucide-react";

import DetailsPanel from "@/components/shared/DetailsPanel";
import StatusPill from "@/components/shared/StatusPill";
import type { Project } from "@/types/projects/project";

/** The project's client, status and dates, first in the detail page's main column. */
export default function ProjectDetailsPanel({ project }: { project: Project }) {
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
        { icon: Clock, label: "Last Updated", value: format(new Date(project.updated_at), "MMM d, yyyy") },
        { icon: CalendarPlus, label: "Created", value: format(new Date(project.created_at), "MMM d, yyyy") },
      ]}
    />
  );
}
