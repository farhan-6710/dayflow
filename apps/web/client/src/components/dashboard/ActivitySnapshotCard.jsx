import { useQuery } from "@tanstack/react-query";
import { Activity } from "lucide-react";

import PanelHeading from "@/components/shared/PanelHeading";
import PanelLink from "@/components/shared/PanelLink";
import LoadingSkeleton from "@/components/shared/LoadingSkeleton";
import FadeIn from "@/components/shared/FadeIn";
import { WORKSPACE_CLIENTS_MANAGEMENT_PATH } from "@/constants/routes/workspaceRoutes";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { cn } from "@/lib/utils";
import { fetchActivitySnapshot } from "@/services/dashboard/dashboardService";

// Loads its own numbers, so a failure here never takes the whole dashboard down
export default function ActivitySnapshotCard() {
  // Fetch the numbers of the card using the dashboard API
  const snapshot = useQuery({
    queryKey: QUERY_KEYS.ACTIVITY_SNAPSHOT,
    queryFn: fetchActivitySnapshot,
  });

  const rows = [
    { label: "Open client tasks", value: snapshot.data?.open_client_tasks },
    { label: "Open meetings", value: snapshot.data?.open_meetings },
  ];

  return (
    <LoadingSkeleton loading={snapshot.isPending}>
      <FadeIn as="section" className={cn(panelClassName, "min-w-0 p-5")}>
        <PanelHeading
          icon={Activity}
          title="Activity snapshot"
          action={<PanelLink to={WORKSPACE_CLIENTS_MANAGEMENT_PATH}>View clients</PanelLink>}
        />
        {snapshot.isLoadingError ? (
          <p className="mt-3 text-sm text-muted-foreground">Couldn't load client activity right now.</p>
        ) : (
          <dl className="mt-3 divide-y divide-border text-sm">
            {rows.map((row) => (
              <div key={row.label} className="flex items-center justify-between gap-3 py-2">
                <dt className="text-muted-foreground">{row.label}</dt>
                {/* "00" only gives the loading skeleton a width */}
                <dd className="tabular-nums">{row.value ?? "00"}</dd>
              </div>
            ))}
          </dl>
        )}
      </FadeIn>
    </LoadingSkeleton>
  );
}
