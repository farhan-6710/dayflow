import ActivityList from "@/components/client-activities/ActivityList";
import type { ActivityListRow } from "@/types/client-activities/activityRow";
import type { ClientActivityRaisedBy } from "@/types/client-activities/clientActivity";
import { isActivityOpen } from "@/utils/client-activities/isActivityOpen";

type ActivityGroupsProps = {
  rows: ActivityListRow[];
  canEdit: boolean;
  raisedBy: ClientActivityRaisedBy;
  onEdit: (row: ActivityListRow) => void;
  onDelete: (row: ActivityListRow) => void;
};

// One kind of activity in two columns, Open and Closed, side by side on wide panels
export default function ActivityGroups({ rows, canEdit, raisedBy, onEdit, onDelete }: ActivityGroupsProps) {
  const groups = [
    { title: "Open", rows: rows.filter((row) => isActivityOpen(row.status)), emptyLabel: "Nothing open." },
    { title: "Closed", rows: rows.filter((row) => !isActivityOpen(row.status)), emptyLabel: "Nothing closed yet." },
  ];

  return (
    <div className="mt-3 grid gap-4 @3xl:grid-cols-2 @3xl:gap-6 @3xl:[&>*+*]:border-l @3xl:[&>*+*]:border-border @3xl:[&>*+*]:pl-6">
      {groups.map((group) => (
        <div key={group.title} className="min-w-0">
          <h3 className="mb-1 text-sm">
            {group.title} <span className="text-muted-foreground tabular-nums">({group.rows.length})</span>
          </h3>
          <ActivityList
            rows={group.rows}
            emptyLabel={group.emptyLabel}
            canEdit={canEdit}
            raisedBy={raisedBy}
            onEdit={onEdit}
            onDelete={onDelete}
          />
        </div>
      ))}
    </div>
  );
}
