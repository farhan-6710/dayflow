import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Activity, FileText, LayoutGrid, Link2 } from "lucide-react";
import { useParams } from "react-router";

import ActivitySummaryStats from "@/components/client-activities/ActivitySummaryStats";
import ProjectDetailHeader from "@/components/projects/ProjectDetailHeader";
import ProjectDetailSections from "@/components/projects/ProjectDetailSections";
import ProjectDetailSkeleton from "@/components/projects/ProjectDetailSkeleton";
import ProjectUnavailable from "@/components/projects/ProjectUnavailable";
import UnderlineTabs from "@/components/shared/UnderlineTabs";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { usePageBreadcrumbs } from "@/hooks/layout/usePageBreadcrumbs";
import { fetchActivitiesByProjectId } from "@/services/client-activities/activitiesService";
import { fetchNotesByProjectId } from "@/services/notes/notesService";
import { fetchProjectLinks } from "@/services/projects/projectLinksService";
import { fetchProjectById } from "@/services/projects/projectsService";

const TABS = [
  { value: "overview", label: "Overview", icon: LayoutGrid },
  { value: "notes", label: "Notes", icon: FileText },
  { value: "references", label: "References", icon: Link2 },
];
const ACTIVITIES_TAB = { value: "activities", label: "Activities", icon: Activity };

// One project: notes, links and client activities
export default function ProjectDetailPage() {
  const { user } = useAuth();

  // Get the project id from the URL
  const { id: projectId = "" } = useParams();

  const [tab, setTab] = useState("overview");

  // Fetch the project using the projects API
  const projectQuery = useQuery({
    queryKey: QUERY_KEYS.PROJECT(projectId),
    queryFn: () => fetchProjectById(projectId),
  });

  // Only the owner opens a project here
  const project = projectQuery.data?.user_id === user?.id ? projectQuery.data : null;

  // Fetch the project's notes using the notes API
  const notes = useQuery({
    queryKey: QUERY_KEYS.NOTES_OF_PROJECT(projectId),
    queryFn: () => fetchNotesByProjectId(projectId),
  });

  // Fetch the project's reference links using the project links API
  const links = useQuery({
    queryKey: QUERY_KEYS.LINKS_OF_PROJECT(projectId),
    queryFn: () => fetchProjectLinks(projectId),
  });

  // Fetch the client activities using the activities API. A personal project has none
  const activities = useQuery({
    queryKey: QUERY_KEYS.ACTIVITIES_OF_PROJECT(projectId),
    queryFn: () => fetchActivitiesByProjectId(projectId),
    enabled: Boolean(project?.project_for),
  });

  usePageBreadcrumbs(project ? [{ label: project.name }] : []);

  // Load everything that failed again
  const retry = () => {
    if (projectQuery.isError) projectQuery.refetch();
    if (notes.isError) notes.refetch();
    if (links.isError) links.refetch();
  };

  // If something could not be loaded, show the error message
  if (projectQuery.isLoadingError || notes.isLoadingError || links.isLoadingError) {
    return <ProjectUnavailable error="Couldn't load this project." onRetry={retry} />;
  }

  // While the data is loading, show the page's skeleton
  if (projectQuery.isPending || notes.isPending || links.isPending) {
    return <ProjectDetailSkeleton />;
  }

  // If the project does not exist, say so
  if (!project) {
    return <ProjectUnavailable error={null} onRetry={retry} />;
  }

  // Render the project page
  return (
    <>
      <ProjectDetailHeader project={project} />
      <div className="grid min-w-0 grid-cols-1 gap-4">
        <div className="border-b border-border">
          <UnderlineTabs
            label="Project sections"
            value={tab}
            onChange={setTab}
            options={project.project_for ? [...TABS, ACTIVITIES_TAB] : TABS}
          />
        </div>
        {project.project_for && tab === "overview" && !activities.isLoadingError && (
          <ActivitySummaryStats activities={activities.data} />
        )}
        <ProjectDetailSections
          project={project}
          tab={tab}
          notes={notes.data}
          links={links.data}
          activities={activities}
        />
      </div>
    </>
  );
}
