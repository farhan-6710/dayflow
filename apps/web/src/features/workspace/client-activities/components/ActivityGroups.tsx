import { ActivityList } from "@/features/workspace/client-activities/components/ActivityList";
import type { ActivityListRow } from "@/features/workspace/client-activities/types/components";
import { isClientActivityOpen } from "@/features/workspace/client-activities/utils/activityFormUtils";

type ActivityGroupsProps = {
  rows: ActivityListRow[];
  isPortal: boolean;
  canEditRow: (row: ActivityListRow) => boolean;
  togglingId: string | null;
  onToggleStatus: (row: ActivityListRow) => void;
  onEdit: (row: ActivityListRow) => void;
  onDelete: (row: ActivityListRow) => void;
};

/** One activity type split into Open and Closed columns (side by side on wide panels). */
export function ActivityGroups({ rows, isPortal, canEditRow, togglingId, onToggleStatus, onEdit, onDelete }: ActivityGroupsProps) {
  const groups = [
    { title: "Open", list: rows.filter((row) => isClientActivityOpen(row.status)), empty: "Nothing open." },
    { title: "Closed", list: rows.filter((row) => !isClientActivityOpen(row.status)), empty: "Nothing closed yet." },
  ];

  return (
    <div className="mt-3 grid gap-4 @3xl:grid-cols-2 @3xl:gap-6 @3xl:[&>*+*]:border-l @3xl:[&>*+*]:border-border @3xl:[&>*+*]:pl-6">
      {groups.map((group) => (
        <div key={group.title} className="min-w-0">
          <h3 className="mb-1 text-sm">
            {group.title} <span className="text-muted-foreground tabular-nums">({group.list.length})</span>
          </h3>
          <ActivityList
            clientLabel={isPortal ? "you" : "client"}
            rows={group.list}
            emptyLabel={group.empty}
            canEditRow={canEditRow}
            togglingId={togglingId}
            onToggleStatus={onToggleStatus}
            onEdit={onEdit}
            onDelete={onDelete}
          />
        </div>
      ))}
    </div>
  );
}
