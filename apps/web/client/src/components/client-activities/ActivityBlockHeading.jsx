import { Activity, Plus } from "lucide-react";

import PanelHeading from "@/components/shared/PanelHeading";
import UnderlineTabs from "@/components/shared/UnderlineTabs";
import { Button } from "@/components/ui/button";
import { ACTIVITY_LABELS } from "@/constants/client-activities/activityOptions";

// The title with the New button, and under it the Tasks, Meetings and Chat tabs. The first row keeps its height
// without the button (Chat has its own message box), so the tabs never move
// isMainAction: the New button is what the page is for, as in the client portal
// rows: null while loading, so the tabs never show a false zero
export default function ActivityBlockHeading({
  title,
  kind,
  onKindChange,
  rows,
  canEdit,
  isMainAction,
  onCreate,
}) {
  return (
    <>
      <div className="flex min-h-10 items-center justify-between gap-3">
        <PanelHeading icon={Activity} title={title} />
        {canEdit && kind !== "chat" && (
          <Button variant={isMainAction ? "brand" : "default"} className="h-10" onClick={onCreate}>
            <Plus aria-hidden="true" />
            New {ACTIVITY_LABELS[kind].singular}
          </Button>
        )}
      </div>
      <div className="mt-3 border-b border-border">
        <UnderlineTabs
          label="Activity type"
          value={kind}
          onChange={onKindChange}
          options={[
            { value: "task", label: ACTIVITY_LABELS.task.tab, count: rows?.task.length },
            { value: "meeting", label: ACTIVITY_LABELS.meeting.tab, count: rows?.meeting.length },
            { value: "chat", label: ACTIVITY_LABELS.chat.tab },
          ]}
        />
      </div>
    </>
  );
}
