import { CircleCheck } from "lucide-react";

import ActivityRow from "@/components/client-activities/ActivityRow";
import type { ActivityListRow } from "@/types/client-activities/activityRow";
import type { ClientActivityRaisedBy } from "@/types/client-activities/clientActivity";

type ActivityListProps = {
  rows: ActivityListRow[];
  emptyLabel: string;
  canEdit: boolean;
  raisedBy: ClientActivityRaisedBy;
  onEdit: (row: ActivityListRow) => void;
  onDelete: (row: ActivityListRow) => void;
};

export default function ActivityList({ rows, emptyLabel, canEdit, raisedBy, onEdit, onDelete }: ActivityListProps) {
  // If the group is empty, say so
  if (rows.length === 0) {
    return (
      <div className="mt-2 flex flex-col items-center gap-2 rounded-lg border border-dashed border-border px-4 py-8 text-sm text-muted-foreground">
        <CircleCheck className="size-6" aria-hidden="true" />
        {emptyLabel}
      </div>
    );
  }

  // In the client portal, clients can only change what they raised themselves
  return (
    <ul>
      {rows.map((row) => (
        <ActivityRow
          key={row.id}
          row={row}
          canEdit={canEdit && (raisedBy === "workspace" || row.raisedBy === "client")}
          clientLabel={raisedBy === "client" ? "you" : "client"}
          onEdit={onEdit}
          onDelete={onDelete}
        />
      ))}
    </ul>
  );
}
