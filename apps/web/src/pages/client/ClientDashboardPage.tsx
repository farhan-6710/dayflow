import { useQuery } from "@tanstack/react-query";
import { CalendarDays, CircleCheck, Folder, Phone } from "lucide-react";

import ClientActivitiesBlock from "@/components/client-activities/ClientActivitiesBlock";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PageHeader from "@/components/shared/PageHeader";
import ResponsiveGreeting from "@/components/shared/ResponsiveGreeting";
import StatsCards from "@/components/shared/StatsCards";
import { CLIENT_PORTAL_PROJECTS_PATH } from "@/constants/routes/clientPortalRoutes";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { useUserDisplay } from "@/hooks/auth/useUserDisplay";
import { fetchPortalActivities, fetchPortalProjects } from "@/services/client-portal/clientPortalService";
import { getProgress } from "@/utils/client-portal/getProgress";

export default function ClientDashboardPage() {
  const { user } = useAuth();
  const userId = user?.id ?? "";
  const { displayName } = useUserDisplay();

  // Get the projects shared with this client
  const projects = useQuery({
    queryKey: QUERY_KEYS.PROJECTS_OF_PORTAL(userId),
    queryFn: fetchPortalProjects,
  });

  // Get the activities, which show their own loading and error
  const activities = useQuery({
    queryKey: QUERY_KEYS.ACTIVITIES_OF_PORTAL(userId),
    queryFn: fetchPortalActivities,
  });

  // The projects to choose from in a new activity, with the freelancer's name
  const projectOptions = (projects.data ?? []).map((project) => ({
    id: project.id,
    name: `${project.name} · ${project.provider_name}`,
  }));

  // Render the client dashboard
  return (
    <>
      <PageHeader
        heading={<ResponsiveGreeting name={displayName} />}
        description="Projects and activities shared with you."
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
              value: projectOptions.length,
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
        <ClientActivitiesBlock activities={activities} projects={projectOptions} raisedBy="client" />
      </div>
    </>
  );
}
