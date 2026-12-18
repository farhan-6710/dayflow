import { useQuery } from "@tanstack/react-query";
import { CalendarDays, CircleCheck, Folder, Phone } from "lucide-react";

import ClientActivitiesBlock from "@/components/client-activities/ClientActivitiesBlock";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PageHeader from "@/components/shared/PageHeader";
import ResponsiveGreeting from "@/components/shared/ResponsiveGreeting";
import StatsCards from "@/components/shared/StatsCards";
import { CLIENT_PORTAL_PROJECTS_PATH } from "@/constants/routes/clientPortalRoutes";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useUserDisplay } from "@/hooks/auth/useUserDisplay";
import { useClientPortal } from "@/hooks/client-portal/useClientPortal";
import { fetchActivitiesByClientId } from "@/services/client-activities/clientActivitiesService";
import { fetchProjectsForClientPortal } from "@/services/client-portal/clientPortalService";
import { getProgress } from "@/utils/client-portal/getProgress";

export default function ClientDashboardPage() {
  const { client } = useClientPortal();
  const { displayName } = useUserDisplay();

  // Get the projects shared with this client
  const projects = useQuery({
    queryKey: QUERY_KEYS.PROJECTS_OF_PORTAL(client.id),
    queryFn: () => fetchProjectsForClientPortal(client.company_name),
  });

  // Get the activities, which show their own loading and error
  const activities = useQuery({
    queryKey: QUERY_KEYS.ACTIVITIES_OF_CLIENT(client.id),
    queryFn: () => fetchActivitiesByClientId(client.id),
  });

  const activeProjects = (projects.data ?? []).filter((project) => project.is_active);

  // Render the client dashboard
  return (
    <>
      <PageHeader
        heading={<ResponsiveGreeting name={displayName} />}
        description={`Projects and activities for ${client.company_name}.`}
      />
      <div className="grid min-w-0 gap-4">
        {projects.isError && (
          <ErrorBanner message="Couldn't load your projects." onRetry={() => void projects.refetch()} />
        )}
        <StatsCards
          isLoading={projects.isPending || activities.isPending}
          cards={[
            {
              id: "projects",
              label: "Active projects",
              value: activeProjects.length,
              description: "Shared with you",
              icon: Folder,
              href: CLIENT_PORTAL_PROJECTS_PATH,
            },
            {
              id: "tasks",
              label: "Tasks completed",
              icon: CircleCheck,
              ...getProgress(activities.data?.tasks ?? [], "tasks"),
            },
            {
              id: "meetings",
              label: "Meetings completed",
              icon: CalendarDays,
              ...getProgress(activities.data?.meetings ?? [], "meetings"),
            },
            {
              id: "calls",
              label: "Calls attended",
              icon: Phone,
              ...getProgress(activities.data?.calls ?? [], "calls"),
            },
          ]}
        />
        <ClientActivitiesBlock activities={activities} projects={activeProjects} raisedBy="client" />
      </div>
    </>
  );
}
