import { useQuery } from "@tanstack/react-query";
import { CalendarDays, CircleCheck, Folder, Hourglass } from "lucide-react";

import ClientActivitiesBlock from "@/components/client-activities/ClientActivitiesBlock";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PageHeader from "@/components/shared/PageHeader";
import ResponsiveGreeting from "@/components/shared/ResponsiveGreeting";
import StatsCards from "@/components/shared/StatsCards";
import { CLIENT_PORTAL_PROJECTS_PATH } from "@/constants/routes/clientPortalRoutes";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useUserDisplay } from "@/hooks/auth/useUserDisplay";
import { fetchPortalActivities, fetchPortalProjects } from "@/services/client-portal/clientPortalService";
import { isActivityOpen } from "@/utils/client-activities/isActivityOpen";
import { getProgress } from "@/utils/client-portal/getProgress";

// Client portal home: numbers and activities of the shared projects
export default function ClientDashboardPage() {
  const { displayName } = useUserDisplay();

  // Fetch the projects shared with this client using the portal API
  const projects = useQuery({
    queryKey: QUERY_KEYS.PROJECTS_OF_PORTAL,
    queryFn: fetchPortalProjects,
  });

  // Fetch the activities using the portal API. The block shows its own loading and error
  const activities = useQuery({
    queryKey: QUERY_KEYS.ACTIVITIES_OF_PORTAL,
    queryFn: fetchPortalActivities,
  });

  // The projects to choose from in a new activity, with the freelancer's name
  const projectOptions = (projects.data ?? []).map((project) => ({
    id: project.id,
    name: `${project.name} · ${project.provider_name}`,
  }));

  // Count what is still open, tasks and meetings together
  const openCount = [...(activities.data?.tasks ?? []), ...(activities.data?.meetings ?? [])].filter((activity) =>
    isActivityOpen(activity.status),
  ).length;

  // Render the client dashboard
  return (
    <>
      <PageHeader
        heading={<ResponsiveGreeting name={displayName} />}
        description="Projects and activities shared with you."
      />
      <div className="grid min-w-0 gap-4">
        {projects.isError && (
          <ErrorBanner message="Couldn't load your projects." onRetry={() => projects.refetch()} />
        )}
        {!projects.isLoadingError && !activities.isLoadingError && (
          <StatsCards
            isLoading={projects.isPending || activities.isPending}
            cards={[
              {
                id: "projects",
                label: "Active projects",
                value: projectOptions.length,
                description: "Shared with you",
                icon: Folder,
                art: "line",
                href: CLIENT_PORTAL_PROJECTS_PATH,
              },
              {
                id: "tasks",
                label: "Tasks completed",
                icon: CircleCheck,
                art: "rings",
                tone: "success",
                ...getProgress(activities.data?.tasks ?? [], "tasks"),
              },
              {
                id: "meetings",
                label: "Meetings completed",
                icon: CalendarDays,
                art: "rings",
                tone: "success",
                ...getProgress(activities.data?.meetings ?? [], "meetings"),
              },
              {
                id: "open",
                label: "Still open",
                value: openCount,
                description: "Tasks and meetings",
                icon: Hourglass,
                art: "bars",
                tone: "brand",
              },
            ]}
          />
        )}
        <ClientActivitiesBlock activities={activities} projects={projectOptions} raisedBy="client" />
      </div>
    </>
  );
}
