import { useState } from "react";
import type { UseQueryResult } from "@tanstack/react-query";
import { AnimatePresence } from "framer-motion";

import ActivityBlockHeading from "@/components/client-activities/ActivityBlockHeading";
import ActivityFormDialog from "@/components/client-activities/ActivityFormDialog";
import ActivityGroups from "@/components/client-activities/ActivityGroups";
import DeleteActivityDialog from "@/components/client-activities/DeleteActivityDialog";
import EmptyState from "@/components/shared/EmptyState";
import ErrorBanner from "@/components/shared/ErrorBanner";
import Phantom from "@/components/shared/Phantom";
import Reveal from "@/components/shared/Reveal";
import TableSkeleton from "@/components/shared/TableSkeleton";
import { ACTIVITY_LABELS, ACTIVITY_SKELETON_CELLS } from "@/constants/client-activities/activityOptions";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";
import type { ActivityProjectOption } from "@/types/client-activities/activityForms";
import type { ActivityKind, ActivityListRow } from "@/types/client-activities/activityRow";
import type { ClientActivities, ClientActivityRaisedBy } from "@/types/client-activities/clientActivity";
import { buildActivityRows } from "@/utils/client-activities/activityRows";

type ClientActivitiesBlockProps = {
  /** The query that loads the activities, from the page */
  activities: UseQueryResult<ClientActivities>;
  /** On a project page: new activities go to this project */
  projectId?: string;
  /** On a client page: the projects to choose from */
  projects?: ActivityProjectOption[];
  canEdit?: boolean;
  /** "client" in the client portal, where clients can only change what they raised themselves */
  raisedBy?: ClientActivityRaisedBy;
};

// Tasks, meetings and calls with a client. Used by the workspace and the client portal
export default function ClientActivitiesBlock({
  activities,
  projectId,
  projects,
  canEdit = true,
  raisedBy = "workspace",
}: ClientActivitiesBlockProps) {
  const [kind, setKind] = useState<ActivityKind>("task");

  // The open dialogs, null when closed
  const [editing, setEditing] = useState<ActivityListRow | "new" | null>(null);
  const [deleting, setDeleting] = useState<ActivityListRow | null>(null);

  // Every kind as rows. A list across projects also shows each project's name
  const rows = buildActivityRows(activities.data, !projectId);
  const labels = ACTIVITY_LABELS[kind];

  // Deleting from the edit dialog closes it and asks first
  const askToDelete = (row: ActivityListRow) => {
    setEditing(null);
    setDeleting(row);
  };

  return (
    <Phantom loading={activities.isPending}>
      <Reveal as="section" className={cn(panelClassName, "@container min-w-0 p-4 sm:p-5")}>
        <ActivityBlockHeading
          title={raisedBy === "client" ? "Activities" : "Client Activities"}
          kind={kind}
          onKindChange={setKind}
          rows={activities.data ? rows : null}
          canEdit={canEdit}
          onCreate={() => setEditing("new")}
        />
        {activities.isError && (
          <div className="mt-4">
            <ErrorBanner message="Couldn't load client activities." onRetry={() => void activities.refetch()} />
          </div>
        )}
        {activities.isPending && (
          <div className="mt-3">
            <TableSkeleton rows={3} flush cells={ACTIVITY_SKELETON_CELLS} />
          </div>
        )}
        {activities.data && rows[kind].length === 0 && (
          <EmptyState
            bare
            className="mt-3 py-6"
            image="icon-empty-activities"
            title={`No ${labels.plural} yet`}
            description={
              canEdit ? `Add one to keep ${labels.plural} in view for both of you.` : `${labels.tab} will show up here.`
            }
          />
        )}
        {rows[kind].length > 0 && (
          <ActivityGroups
            rows={rows[kind]}
            canEdit={canEdit}
            raisedBy={raisedBy}
            onEdit={setEditing}
            onDelete={askToDelete}
          />
        )}
        <AnimatePresence>
          {editing && (
            <ActivityFormDialog
              key={editing === "new" ? "new" : editing.id}
              kind={kind}
              row={editing === "new" ? null : editing}
              projectId={projectId}
              projects={projects}
              raisedBy={raisedBy}
              onClose={() => setEditing(null)}
              onDelete={askToDelete}
            />
          )}
        </AnimatePresence>
        <AnimatePresence>
          {deleting && <DeleteActivityDialog key={deleting.id} row={deleting} raisedBy={raisedBy} onClose={() => setDeleting(null)} />}
        </AnimatePresence>
      </Reveal>
    </Phantom>
  );
}
