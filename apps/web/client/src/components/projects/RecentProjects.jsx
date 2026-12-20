import { formatDistanceToNow } from "date-fns";
import { Clock } from "lucide-react";
import { Link } from "react-router";

import PanelHeading from "@/components/shared/PanelHeading";
import ProjectChip from "@/components/shared/ProjectChip";
import Reveal from "@/components/shared/Reveal";
import { buildProjectPath } from "@/constants/routes/workspaceRoutes";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";

// The projects that changed last, as a short way back to them
export default function RecentProjects({ projects }) {
  return (
    <Reveal as="section" className={cn(panelClassName, "min-w-0 p-5")}>
      <PanelHeading icon={Clock} title="Recently updated" />
      <ul className="mt-2">
        {projects.map((project) => (
          <li key={project.id} className="border-b border-border last:border-b-0">
            <Link
              to={buildProjectPath(project.id)}
              className="-mx-2 flex items-center gap-3 rounded-lg px-2 py-2.5 outline-none hover:bg-accent focus-visible:ring-[3px] focus-visible:ring-ring/50"
            >
              <ProjectChip color={project.color_hex} />
              <span className="min-w-0 flex-1">
                <span className="block truncate">{project.name}</span>
                <span className="block text-sm text-muted-foreground">
                  {formatDistanceToNow(new Date(project.updated_at), { addSuffix: true })}
                </span>
              </span>
            </Link>
          </li>
        ))}
      </ul>
    </Reveal>
  );
}
