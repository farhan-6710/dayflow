import { useQuery } from "@tanstack/react-query";
import { Activity } from "lucide-react";

import PanelHeading from "@/components/shared/PanelHeading";
import PanelLink from "@/components/shared/PanelLink";
import Phantom from "@/components/shared/Phantom";
import Reveal from "@/components/shared/Reveal";
import { WORKSPACE_CLIENTS_MANAGEMENT_PATH } from "@/constants/routes/workspaceRoutes";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { cn } from "@/lib/utils";
import { fetchOpenActivityCounts } from "@/services/client-activities/clientActivitiesService";

// Loads its own numbers, so a failure here never takes the whole dashboard down
export default function ActivitySnapshotCard() {
  const { user } = useAuth();
  const userId = user?.id ?? "";

  // Count the open activities on this user's projects
  const counts = useQuery({
    queryKey: QUERY_KEYS.ACTIVITIES_OPEN_COUNT(userId),
    queryFn: () => fetchOpenActivityCounts(userId),
  });

  const rows = [
    { label: "Open client tasks", value: counts.data?.tasks },
    { label: "Open meetings", value: counts.data?.meetings },
    { label: "Open calls", value: counts.data?.calls },
  ];

  return (
    <Phantom loading={counts.isPending}>
      <Reveal as="section" className={cn(panelClassName, "min-w-0 p-5")}>
        <PanelHeading
          icon={Activity}
          title="Activity snapshot"
          action={<PanelLink to={WORKSPACE_CLIENTS_MANAGEMENT_PATH}>View clients</PanelLink>}
        />
        {counts.isLoadingError ? (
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
      </Reveal>
    </Phantom>
  );
}
