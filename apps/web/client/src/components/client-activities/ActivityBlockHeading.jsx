import { Activity, Plus } from "lucide-react";

import PanelHeading from "@/components/shared/PanelHeading";
import UnderlineTabs from "@/components/shared/UnderlineTabs";
import { Button } from "@/components/ui/button";
import { ACTIVITY_LABELS } from "@/constants/client-activities/activityOptions";

// The title, the Tasks, Meetings and Calls tabs with their counts, and the New button
// rows: null while loading, so the tabs never show a false zero
export default function ActivityBlockHeading({
  title,
  kind,
  onKindChange,
  rows,
  canEdit,
  onCreate,
}) {
  return (
    <PanelHeading
      icon={Activity}
      title={title}
      action={
        <div className="flex flex-wrap items-center gap-2">
          <UnderlineTabs
            label="Activity type"
            value={kind}
            onChange={onKindChange}
            options={[
              { value: "task", label: ACTIVITY_LABELS.task.tab, count: rows?.task.length },
              { value: "meeting", label: ACTIVITY_LABELS.meeting.tab, count: rows?.meeting.length },
              { value: "call", label: ACTIVITY_LABELS.call.tab, count: rows?.call.length },
            ]}
          />
          {canEdit && (
            <Button className="h-10" onClick={onCreate}>
              <Plus aria-hidden="true" />
              New {ACTIVITY_LABELS[kind].singular}
            </Button>
          )}
        </div>
      }
    />
  );
}
