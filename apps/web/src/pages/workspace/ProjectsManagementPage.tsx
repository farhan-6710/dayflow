import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { CircleCheck, CircleOff, Folder, Plus, Users } from "lucide-react";
import { AnimatePresence } from "framer-motion";

import DeleteProjectDialog from "@/components/projects/DeleteProjectDialog";
import ProjectFormDialog from "@/components/projects/ProjectFormDialog";
import ProjectsTable from "@/components/projects/ProjectsTable";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PageHeader from "@/components/shared/PageHeader";
import SummaryStats from "@/components/shared/SummaryStats";
import { Button } from "@/components/ui/button";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { fetchProjects } from "@/services/projects/projectsService";
import type { Project } from "@/types/projects/project";
import { newThisMonthLabel } from "@/utils/shared/newThisMonthLabel";

export default function ProjectsManagementPage() {
  const { user } = useAuth();
  const userId = user?.id ?? "";

  // The open dialogs, null when closed
  const [editing, setEditing] = useState<Project | "new" | null>(null);
  const [deleting, setDeleting] = useState<Project | null>(null);

  // Get the projects
  const projects = useQuery({
    queryKey: QUERY_KEYS.PROJECTS_OF_USER(userId),
    queryFn: () => fetchProjects(userId),
  });

  // Deleting from the edit dialog closes it and asks first
  const askToDelete = (project: Project) => {
    setEditing(null);
    setDeleting(project);
  };

  const projectList = projects.data ?? [];
  const activeCount = projectList.filter((project) => project.is_active).length;
  const clientCount = projectList.filter((project) => project.project_for).length;

  // Render the projects page
  return (
    <>
      <PageHeader
        heading="Projects Management"
        description="Organize your client and personal projects, with their notes and links, in one place."
        actions={
          <Button size="lg" onClick={() => setEditing("new")}>
            <Plus aria-hidden="true" />
            New Project
          </Button>
        }
      />
      {projects.isError && (
        <div className="mb-4">
          <ErrorBanner message="Couldn't load your projects." onRetry={() => void projects.refetch()} />
        </div>
      )}
      {!projects.isLoadingError && (
        <div className="grid min-w-0 grid-cols-1 gap-4">
          <SummaryStats
            isLoading={projects.isPending}
            items={[
              {
                id: "total",
                label: "Total Projects",
                value: projectList.length,
                icon: Folder,
                trend: newThisMonthLabel(projectList),
              },
              { id: "active", label: "Active Projects", value: activeCount, icon: CircleCheck },
              { id: "inactive", label: "Inactive", value: projectList.length - activeCount, icon: CircleOff },
              { id: "client", label: "Client Projects", value: clientCount, icon: Users },
            ]}
          />
          <ProjectsTable
            projects={projectList}
            isLoading={projects.isPending}
            onCreate={() => setEditing("new")}
            onEdit={setEditing}
            onDelete={askToDelete}
          />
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
