import { useState } from "react";
import { Folder, Plus } from "lucide-react";
import { Link } from "react-router";
import { AnimatePresence } from "framer-motion";

import EmptyState from "@/components/shared/EmptyState";
import PanelHeading from "@/components/shared/PanelHeading";
import ProjectChip from "@/components/shared/ProjectChip";
import Reveal from "@/components/shared/Reveal";
import StatusPill from "@/components/shared/StatusPill";
import { Button } from "@/components/ui/button";
import { buildProjectPath } from "@/constants/routes/workspaceRoutes";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";
import ProjectFormDialog from "@/components/projects/ProjectFormDialog";
import type { Client } from "@/types/clients/client";
import type { Project } from "@/types/projects/project";

type ClientProjectsSectionProps = {
  client: Client;
  projects: Project[];
};

export default function ClientProjectsSection({ client, projects }: ClientProjectsSectionProps) {
  const [creating, setCreating] = useState(false);

  return (
    <Reveal as="section" className={cn(panelClassName, "min-w-0 p-5")}>
      <PanelHeading
        icon={Folder}
        title="Projects"
        action={
          client.is_active && (
            <Button variant="outline" className="h-10" onClick={() => setCreating(true)}>
              <Plus aria-hidden="true" />
              New Project
            </Button>
          )
        }
      />
      {projects.length === 0 ? (
        <EmptyState
          bare
          className="py-6"
          image="icon-empty-projects"
          title="No projects yet"
          description="Projects you create for this client appear in their portal while they have access."
        />
      ) : (
        <ul className="mt-2">
          {projects.map((project) => (
            <li key={project.id} className="border-b border-border last:border-b-0">
              <Link
                to={buildProjectPath(project.id)}
                className="-mx-2 flex items-center gap-3 rounded-lg px-2 py-2.5 outline-none hover:bg-accent focus-visible:ring-[3px] focus-visible:ring-ring/50"
              >
                <ProjectChip name={project.name} color={project.color_hex} />
                <span className="min-w-0 flex-1 truncate">{project.name}</span>
                <StatusPill active={project.is_active}>{project.is_active ? "Active" : "Inactive"}</StatusPill>
              </Link>
            </li>
          ))}
        </ul>
      )}
      <AnimatePresence>
        {creating && (
          <ProjectFormDialog key="dialog" project={null} fixedClientId={client.id} onClose={() => setCreating(false)} />
        )}
      </AnimatePresence>
    </Reveal>
  );
}
