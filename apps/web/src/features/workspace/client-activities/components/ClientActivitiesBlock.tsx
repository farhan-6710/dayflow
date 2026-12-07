import { useEffect, useState } from "react";

import { ActivityBlockHeading } from "@/features/workspace/client-activities/components/ActivityBlockHeading";
import { ActivityDialogs, type ActivityDialogState } from "@/features/workspace/client-activities/components/ActivityDialogs";
import { ActivityGroups } from "@/features/workspace/client-activities/components/ActivityGroups";
import { ACTIVITY_SKELETON_CELLS, ACTIVITY_TABS } from "@/features/workspace/client-activities/constants/activityOptions";
import { useClientActivities } from "@/features/workspace/client-activities/hooks/useClientActivities";
import type {
  ActivityKind,
  ActivityListRow,
  ClientActivitiesBlockProps,
} from "@/features/workspace/client-activities/types/components";
import { ConfirmationModal } from "@/shared/components/ConfirmationModal";
import { EmptyState } from "@/shared/components/EmptyState";
import { ErrorBanner } from "@/shared/components/ErrorBanner";
import { TableSkeleton } from "@/shared/components/TableSkeleton";
import { Phantom } from "@/shared/components/Phantom";
import { Reveal } from "@/shared/components/Reveal";
import { panelClassName } from "@/shared/constants/layoutStyles";
import { cn } from "@/shared/lib/utils";

export function ClientActivitiesBlock(props: ClientActivitiesBlockProps) {
  const { canEdit = true, activityRaisedBy = "workspace" } = props;
  const activities = useClientActivities(props);
  const [activeKind, setActiveKind] = useState<ActivityKind>("task");
  const [dialog, setDialog] = useState<ActivityDialogState>(null);

  const { loading, rows } = activities;
  const { onRowsChange } = props;
  useEffect(() => {
    if (!loading) {
      onRowsChange?.(rows);
    }
  }, [loading, rows, onRowsChange]);

  const isPortal = activityRaisedBy === "client";

  function canEditRow(row: ActivityListRow) {
    return canEdit && (activityRaisedBy !== "client" || row.raisedBy === "client");
  }

  const activeTab = ACTIVITY_TABS.find((tab) => tab.kind === activeKind) ?? ACTIVITY_TABS[0];
  const activeRows = activities.rows[activeKind];

  const panel = (
    <Reveal as="section" className={cn(panelClassName, "@container min-w-0 p-4 sm:p-5")}>
      <ActivityBlockHeading
        isPortal={isPortal}
        activeKind={activeKind}
        onKindChange={setActiveKind}
        rows={activities.loading ? null : activities.rows}
        canEdit={canEdit}
        onCreate={() => setDialog({ kind: activeKind, source: null })}
      />

      {activities.error ? (
        <div className="mt-4">
          <ErrorBanner message={activities.error} onRetry={activities.reload} />
        </div>
      ) : null}

      {activities.loading ? (
        <div className="mt-3">
          <TableSkeleton rows={3} flush cells={ACTIVITY_SKELETON_CELLS} />
        </div>
      ) : activeRows.length === 0 && !activities.error ? (
        <EmptyState
          bare
          className="mt-3 py-6"
          image="icon-empty-activities"
          title={`No ${activeTab.plural} yet`}
          description={canEdit ? `Add one to keep ${activeTab.plural} in view for both of you.` : `${activeTab.label} will show up here.`}
        />
      ) : (
        <ActivityGroups
          rows={activeRows}
          isPortal={isPortal}
          canEditRow={canEditRow}
          togglingId={activities.togglingId}
          onToggleStatus={activities.toggleStatus}
          onEdit={(row) => setDialog({ kind: row.source.kind, source: row.source })}
          onDelete={activities.setRowToDelete}
        />
      )}

      <ActivityDialogs
        dialog={dialog}
        onClose={() => setDialog(null)}
        activities={activities}
        fixedProjectId={props.scope === "project" ? props.projectId : undefined}
        projectOptions={props.scope === "client" ? props.projects : undefined}
      />
      <ConfirmationModal
        open={activities.rowToDelete !== null}
        onOpenChange={(open) => !open && activities.setRowToDelete(null)}
        title={`Delete "${activities.rowToDelete?.title ?? ""}"?`}
        description={`This removes it for you and your ${isPortal ? "provider" : "client"}, and can't be undone.`}
        confirmLabel="Delete"
        confirmVariant="destructive"
        loading={activities.deleting}
        onConfirm={activities.confirmDelete}
      />
    </Reveal>
  );

  return activities.loading ? <Phantom>{panel}</Phantom> : panel;
}
