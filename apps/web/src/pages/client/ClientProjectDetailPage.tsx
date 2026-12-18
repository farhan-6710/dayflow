import { useQuery } from "@tanstack/react-query";
import { useParams } from "react-router";

import ClientActivitiesBlock from "@/components/client-activities/ClientActivitiesBlock";
import ClientActivitiesSkeleton from "@/components/client-activities/ClientActivitiesSkeleton";
import BackLink from "@/components/shared/BackLink";
import EmptyState from "@/components/shared/EmptyState";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PageHeader from "@/components/shared/PageHeader";
import Phantom from "@/components/shared/Phantom";
import ProjectChip from "@/components/shared/ProjectChip";
import { CLIENT_PORTAL_PROJECTS_PATH } from "@/constants/routes/clientPortalRoutes";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { usePageBreadcrumbs } from "@/hooks/layout/usePageBreadcrumbs";
import { fetchActivitiesByProjectIds } from "@/services/client-activities/clientActivitiesService";
import { fetchPortalProjects } from "@/services/client-portal/clientPortalService";

export default function ClientProjectDetailPage() {
  const { user } = useAuth();
  const userId = user?.id ?? "";

  // Get the project id from the URL
  const { id: projectId = "" } = useParams();

  // Get the projects shared with this client, and find this one
  const projects = useQuery({
    queryKey: QUERY_KEYS.PROJECTS_OF_PORTAL(userId),
    queryFn: fetchPortalProjects,
  });
  const project = projects.data?.find((item) => item.id === projectId);

  // Get the project's activities
  const activities = useQuery({
    queryKey: QUERY_KEYS.ACTIVITIES_OF_PROJECT(projectId),
    queryFn: () => fetchActivitiesByProjectIds([projectId]),
    enabled: Boolean(project),
  });

  usePageBreadcrumbs(project ? [{ label: project.name }] : []);

  // While the data is loading, show the page's skeleton
  if (projects.isPending) {
    return (
      <Phantom>
        <PageHeader heading="A project name" description="Shared by a freelancer" />
        <ClientActivitiesSkeleton title="Activities" />
      </Phantom>
    );
  }

  // If the project could not be loaded, show the error message
  if (projects.isLoadingError) {
    return (
      <div className="space-y-3">
        <BackLink to={CLIENT_PORTAL_PROJECTS_PATH}>Projects</BackLink>
        <ErrorBanner message="Couldn't load this project." onRetry={() => void projects.refetch()} />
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
        heading={
          <span className="flex min-w-0 items-center gap-3">
            <ProjectChip name={project.name} color={project.color_hex} className="size-11 text-base" />
            <span className="min-w-0 break-words">{project.name}</span>
          </span>
        }
        description={`Shared by ${project.provider_name}`}
      />
      <ClientActivitiesBlock activities={activities} projectId={project.id} raisedBy="client" />
    </>
  );
}
