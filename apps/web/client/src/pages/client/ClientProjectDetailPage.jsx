import { useQuery } from "@tanstack/react-query";
import { useParams } from "react-router";

import ActivitiesSection from "@/components/client-activities/ActivitiesSection";
import ActivitiesSkeleton from "@/components/client-activities/ActivitiesSkeleton";
import BackLink from "@/components/shared/BackLink";
import EmptyState from "@/components/shared/EmptyState";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PageHeader from "@/components/shared/PageHeader";
import LoadingSkeleton from "@/components/shared/LoadingSkeleton";
import ProjectChip from "@/components/shared/ProjectChip";
import TasksSection from "@/components/tasks/TasksSection";
import { CLIENT_PORTAL_PROJECTS_PATH } from "@/constants/routes/clientPortalRoutes";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { usePageBreadcrumbs } from "@/hooks/layout/usePageBreadcrumbs";
import { fetchActivitiesByProjectId } from "@/services/client-activities/activitiesService";
import { fetchPortalProjects, fetchPortalTasksByProjectId } from "@/services/client-portal/clientPortalService";

// One shared project with its tasks (to read) and its activities
export default function ClientProjectDetailPage() {
  // Get the project id from the URL
  const { id: projectId = "" } = useParams();

  // Fetch the shared projects using the portal API, and find this one
  const projects = useQuery({
    queryKey: QUERY_KEYS.PROJECTS_OF_PORTAL,
    queryFn: fetchPortalProjects,
  });
  const project = projects.data?.find((item) => item.id === projectId);

  // Fetch the project's activities using the activities API
  const activities = useQuery({
    queryKey: QUERY_KEYS.ACTIVITIES_OF_PROJECT(projectId),
    queryFn: () => fetchActivitiesByProjectId(projectId),
    enabled: Boolean(project),
  });

  usePageBreadcrumbs(project ? [{ label: project.name }] : []);

  // While the data is loading, show the page's skeleton
  if (projects.isPending) {
    return (
      <LoadingSkeleton>
        <PageHeader
          leading={<div className="size-14 rounded-full" />}
          heading="A project name"
          description="Shared by a freelancer"
        />
        <ActivitiesSkeleton title="Activities" />
      </LoadingSkeleton>
    );
  }

  // If the project could not be loaded, show the error message
  if (projects.isLoadingError) {
    return (
      <div className="space-y-3">
        <BackLink to={CLIENT_PORTAL_PROJECTS_PATH}>Projects</BackLink>
        <ErrorBanner message="Couldn't load this project." onRetry={() => projects.refetch()} />
      </div>
    );
  }

  // If the project is not shared with this client, say so
  if (!project) {
    return (
      <div className="space-y-3">
        <BackLink to={CLIENT_PORTAL_PROJECTS_PATH}>Projects</BackLink>
        <EmptyState
          image="icon-empty-projects"
          title="Project not found"
          description="It may no longer be shared with you, or the link is out of date."
        />
      </div>
    );
  }

  // Render the project page
  return (
    <>
      <PageHeader
        leading={<ProjectChip color={project.color_hex} className="size-14" />}
        heading={<span className="break-words">{project.name}</span>}
        description={`Shared by ${project.provider_name}`}
      />
      <div className="grid min-w-0 gap-4">
        <TasksSection
          queryKey={QUERY_KEYS.TASKS_OF_PORTAL_PROJECT(project.id)}
          queryFn={() => fetchPortalTasksByProjectId(project.id)}
        />
        <ActivitiesSection activities={activities} projectId={project.id} raisedBy="client" />
      </div>
    </>
  );
}
