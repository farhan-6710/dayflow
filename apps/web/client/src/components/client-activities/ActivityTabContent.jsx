import OpenAndClosedActivities from "@/components/client-activities/OpenAndClosedActivities";
import EmptyState from "@/components/shared/EmptyState";
import ErrorBanner from "@/components/shared/ErrorBanner";
import TableSkeleton from "@/components/shared/TableSkeleton";
import { ACTIVITY_LABELS, ACTIVITY_SKELETON_CELLS } from "@/constants/client-activities/activityOptions";

// The Tasks or the Meetings tab, with its loading, empty and error states
// activities: the query that loads them
// rows: the tasks or meetings as list rows
export default function ActivityTabContent({ activities, kind, rows, canEdit, raisedBy, onEdit, onDelete }) {
  const labels = ACTIVITY_LABELS[kind];

  return (
    <>
      {activities.isError && (
        <div className="mt-4">
          <ErrorBanner message="Couldn't load client activities." onRetry={() => activities.refetch()} />
        </div>
      )}
      {activities.isPending && (
        <div className="mt-3">
          <TableSkeleton rows={3} flush cells={ACTIVITY_SKELETON_CELLS} />
        </div>
      )}
      {activities.data && rows.length === 0 && (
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
      {rows.length > 0 && (
        <OpenAndClosedActivities rows={rows} canEdit={canEdit} raisedBy={raisedBy} onEdit={onEdit} onDelete={onDelete} />
      )}
    </>
  );
}
