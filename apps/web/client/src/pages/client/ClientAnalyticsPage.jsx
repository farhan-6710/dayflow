import { useQuery } from "@tanstack/react-query";
import { ChartPie, CircleCheck, Hourglass, Layers } from "lucide-react";

import ActivitiesByStatusChart from "@/components/client-portal/ActivitiesByStatusChart";
import ProjectActivityTable from "@/components/client-portal/ProjectActivityTable";
import ChartSkeleton from "@/components/shared/ChartSkeleton";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PageHeader from "@/components/shared/PageHeader";
import StatsCards from "@/components/shared/StatsCards";
import TableSkeleton from "@/components/shared/TableSkeleton";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { fetchPortalActivities, fetchPortalProjects } from "@/services/client-portal/clientPortalService";

// Charts about the activities on the shared projects
export default function ClientAnalyticsPage() {
  // Fetch the projects shared with this client using the portal API
  const projects = useQuery({
    queryKey: QUERY_KEYS.PROJECTS_OF_PORTAL,
    queryFn: fetchPortalProjects,
  });

  // Fetch every activity on those projects using the portal API
  const activities = useQuery({
    queryKey: QUERY_KEYS.ACTIVITIES_OF_PORTAL,
    queryFn: fetchPortalActivities,
  });

  const isLoading = projects.isPending || activities.isPending;

  // Without data there is nothing to count, so only the error message shows
  const hasFailed = projects.isLoadingError || activities.isLoadingError;

  // Load both again after an error
  const retry = () => {
    projects.refetch();
    activities.refetch();
  };

  // Count the tasks and meetings together
  const statuses = [
    ...(activities.data?.tasks ?? []),
    ...(activities.data?.meetings ?? []),
  ].map((activity) => activity.status);
  const completedCount = statuses.filter((status) => status === "completed").length;
  const completionRate = statuses.length > 0 ? Math.round((completedCount / statuses.length) * 100) : 0;

  // Render the analytics page
  return (
    <>
      <PageHeader heading="Analytics" description="How the work on your projects is moving." />
      <div className="grid min-w-0 gap-4">
        {(projects.isError || activities.isError) && (
          <ErrorBanner message="Couldn't load your projects and activities." onRetry={retry} />
        )}
        {!hasFailed && (
          <StatsCards
            isLoading={isLoading}
            cards={[
              {
                id: "total",
                label: "All activities",
                value: statuses.length,
                icon: Layers,
                art: "line",
                description: "Tasks and meetings",
              },
              {
                id: "open",
                label: "Open",
                value: statuses.length - completedCount,
                icon: Hourglass,
                art: "bars",
                tone: "brand",
                description: "Pending or in progress",
              },
              {
                id: "completed",
                label: "Completed",
                value: completedCount,
                icon: CircleCheck,
                art: "rings",
                tone: "success",
                description: "Finished so far",
              },
              {
                id: "rate",
                label: "Completion rate",
                value: `${completionRate}%`,
                icon: ChartPie,
                art: "rings",
                description: "Share of activities done",
              },
            ]}
          />
        )}
        <div className="grid min-w-0 items-start gap-4 lg:grid-cols-2">
          {isLoading && (
            <>
              <ChartSkeleton title="Activities by status" chartClassName="h-64" />
              <TableSkeleton rows={4} panel title="By project" cells={["A project name goes here", "00", "00"]} />
            </>
          )}
          {projects.data && activities.data && (
            <>
              <ActivitiesByStatusChart activities={activities.data} />
              <ProjectActivityTable projects={projects.data} activities={activities.data} />
            </>
          )}
        </div>
      </div>
    </>
  );
}
