import { useQuery } from "@tanstack/react-query";
import { FolderKanban, Hourglass } from "lucide-react";

import ErrorBanner from "@/components/shared/ErrorBanner";
import LoadingSkeleton from "@/components/shared/LoadingSkeleton";
import StatCard from "@/components/shared/StatCard";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { fetchDashboardStats } from "@/services/dashboard/dashboardService";

// Open tasks and projects on the account page
export default function AccountStats() {
  // Fetch the numbers using the dashboard API
  const stats = useQuery({
    queryKey: QUERY_KEYS.DASHBOARD_STATS(),
    queryFn: () => fetchDashboardStats(),
  });

  const pendingTasks = stats.data?.pending_tasks ?? 0;
  const projects = stats.data?.total_projects ?? 0;
  const items = [
    { label: "Pending tasks", value: pendingTasks, description: "Still open", icon: Hourglass, tone: "brand" },
    { label: "Projects", value: projects, description: "In your workspace", icon: FolderKanban },
  ];

  return (
    <div className="grid min-w-0 gap-4">
      {stats.isError && <ErrorBanner message="Couldn't load account overview." onRetry={() => stats.refetch()} />}
      {!stats.isLoadingError && (
        <LoadingSkeleton loading={stats.isPending}>
          <div className="grid min-w-0 gap-4 sm:grid-cols-2">
            {items.map((item) => (
              <StatCard key={item.label} card={item} />
            ))}
          </div>
        </LoadingSkeleton>
      )}
    </div>
  );
}
