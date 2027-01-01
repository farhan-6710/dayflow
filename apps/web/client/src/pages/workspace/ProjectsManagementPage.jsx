import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { AnimatePresence } from "framer-motion";

import DeleteProjectDialog from "@/components/projects/DeleteProjectDialog";
import ProjectFormDialog from "@/components/projects/ProjectFormDialog";
import ProjectsTable from "@/components/projects/ProjectsTable";
import RecentProjects from "@/components/projects/RecentProjects";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PageHeader from "@/components/shared/PageHeader";
import { avatarStyle } from "@/constants/shared/avatarColors";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { cn } from "@/lib/utils";
import { fetchProjects } from "@/services/projects/projectsService";

/** Overlapping circles with the first letter and colour of a few projects, as on mobile. */
function ProjectAvatars({ projects }) {
  return (
    <div aria-hidden="true" className="flex">
      {projects.map((project) => (
        <span
          key={project.id}
          style={avatarStyle(project.color_hex)}
          className="flex size-9 items-center justify-center rounded-full border-3 border-card select-none not-first:-ml-3 sm:not-first:-ml-4 max-sm:nth-4:hidden sm:size-14 sm:text-xl"
        >
          {project.name.charAt(0).toUpperCase()}
        </span>
      ))}
    </div>
  );
}

// The list of projects
export default function ProjectsManagementPage() {
  // The open dialogs, null when closed
  const [editing, setEditing] = useState(null);
  const [deleting, setDeleting] = useState(null);

  // Fetch the projects using the projects API
  const projects = useQuery({
    queryKey: QUERY_KEYS.PROJECTS,
    queryFn: fetchProjects,
  });

  // Deleting from the edit dialog closes it and asks first
  const askToDelete = (project) => {
    setEditing(null);
    setDeleting(project);
  };

  const projectList = projects.data ?? [];
  const activeProjects = projectList.filter((project) => project.is_active);
  const clientCount = new Set(activeProjects.map((project) => project.project_for).filter(Boolean)).size;

  // The projects that changed last, newest first
  const recentProjects = [...projectList].sort((a, b) => new Date(b.updated_at) - new Date(a.updated_at));

  // Render the projects page
  return (
    <>
      <PageHeader
        heading="Projects Management"
        // A blank line until the projects are there, so nothing jumps
        description={
          projects.data ? `${activeProjects.length} active, for ${clientCount} ${clientCount === 1 ? "client" : "clients"}` : "\u00a0"
        }
        aside={<ProjectAvatars projects={recentProjects.slice(0, 4)} />}
      />
      {projects.isError && (
        <div className="mb-4">
          <ErrorBanner message="Couldn't load your projects." onRetry={() => projects.refetch()} />
        </div>
      )}
      {!projects.isLoadingError && (
        <div className={cn("grid min-w-0 items-start gap-4", (projects.isPending || projectList.length > 0) && "xl:grid-cols-[minmax(0,1fr)_20rem]")}>
          <ProjectsTable
            projects={projectList}
            isLoading={projects.isPending}
            onCreate={() => setEditing("new")}
            onEdit={setEditing}
            onDelete={askToDelete}
          />
          {/* Beside the list on wide screens only, and it stays there while the list scrolls */}
          {projectList.length > 0 && (
            <div className="hidden min-w-0 xl:sticky xl:top-4 xl:block">
              <RecentProjects projects={recentProjects.slice(0, 5)} />
            </div>
          )}
        </div>
      )}
      <AnimatePresence>
        {editing && (
          <ProjectFormDialog
            key={editing === "new" ? "new" : editing.id}
            project={editing === "new" ? null : editing}
            onClose={() => setEditing(null)}
            onDelete={askToDelete}
          />
        )}
      </AnimatePresence>
      <AnimatePresence>
        {deleting && <DeleteProjectDialog key={deleting.id} project={deleting} onClose={() => setDeleting(null)} />}
      </AnimatePresence>
    </>
  );
}
