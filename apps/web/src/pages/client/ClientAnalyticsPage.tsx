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
import { useClientPortal } from "@/hooks/client-portal/useClientPortal";
import { fetchActivitiesByClientId } from "@/services/client-activities/clientActivitiesService";
import { fetchProjectsForClientPortal } from "@/services/client-portal/clientPortalService";

export default function ClientAnalyticsPage() {
  const { client } = useClientPortal();

  // Get the projects shared with this client
  const projects = useQuery({
    queryKey: QUERY_KEYS.PROJECTS_OF_PORTAL(client.id),
    queryFn: () => fetchProjectsForClientPortal(client.company_name),
  });

  // Get every activity on those projects
  const activities = useQuery({
    queryKey: QUERY_KEYS.ACTIVITIES_OF_CLIENT(client.id),
    queryFn: () => fetchActivitiesByClientId(client.id),
  });

  const isLoading = projects.isPending || activities.isPending;

  // Load both again after an error
  const retry = () => {
    void projects.refetch();
    void activities.refetch();
  };

  // Count the tasks, meetings and calls together
  const statuses = [
    ...(activities.data?.tasks ?? []),
    ...(activities.data?.meetings ?? []),
    ...(activities.data?.calls ?? []),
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
        <StatsCards
          isLoading={isLoading}
          cards={[
            {
              id: "total",
              label: "All activities",
              value: statuses.length,
              icon: Layers,
              description: "Tasks, meetings and calls",
            },
            {
              id: "open",
              label: "Open",
              value: statuses.length - completedCount,
              icon: Hourglass,
              description: "Pending or in progress",
            },
            {
              id: "completed",
              label: "Completed",
              value: completedCount,
              icon: CircleCheck,
              description: "Finished so far",
            },
            {
              id: "rate",
              label: "Completion rate",
              value: `${completionRate}%`,
              icon: ChartPie,
              description: "Share of activities done",
            },
          ]}
        />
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
