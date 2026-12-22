import { useQuery } from "@tanstack/react-query";
import { CalendarDays, CircleCheck, Folder, Hourglass } from "lucide-react";

import ActivitiesSection from "@/components/client-activities/ActivitiesSection";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PageHeader from "@/components/shared/PageHeader";
import ResponsiveGreeting from "@/components/shared/ResponsiveGreeting";
import StatsCards from "@/components/shared/StatsCards";
import { CLIENT_PORTAL_PROJECTS_PATH } from "@/constants/routes/clientPortalRoutes";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useSignedInUser } from "@/hooks/auth/useSignedInUser";
import { fetchPortalActivities, fetchPortalProjects } from "@/services/client-portal/clientPortalService";
import { isActivityOpen } from "@/utils/client-activities/isActivityOpen";

// The "3/5" and "2 still open" parts of a card on the client dashboard
function getProgress(items, noun) {
  const doneCount = items.filter((item) => item.status === "completed").length;
  const openCount = items.length - doneCount;
  const value = `${doneCount}/${items.length}`;

  if (items.length === 0) {
    return { value, description: `No ${noun} yet` };
  }
  if (openCount === 0) {
    return { value, description: `All ${noun} are completed` };
  }
  return { value, description: `${openCount} still open` };
}

// Client portal home: numbers and activities of the shared projects
export default function ClientDashboardPage() {
  const { displayName } = useSignedInUser();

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
        heading={<ResponsiveGreeting name={<span className="text-brand-gradient">{displayName}</span>} />}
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
                href: CLIENT_PORTAL_PROJECTS_PATH,
              },
              {
                id: "tasks",
                label: "Tasks completed",
                icon: CircleCheck,
                tone: "success",
                ...getProgress(activities.data?.tasks ?? [], "tasks"),
              },
              {
                id: "meetings",
                label: "Meetings completed",
                icon: CalendarDays,
                tone: "success",
                ...getProgress(activities.data?.meetings ?? [], "meetings"),
              },
              {
                id: "open",
                label: "Still open",
                value: openCount,
                description: "Tasks and meetings",
                icon: Hourglass,
                tone: "brand",
              },
            ]}
          />
        )}
        <ActivitiesSection activities={activities} projects={projectOptions} raisedBy="client" />
      </div>
    </>
  );
}
