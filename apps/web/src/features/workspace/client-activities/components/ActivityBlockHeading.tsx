import { Activity, Plus } from "lucide-react";

import { ACTIVITY_TABS } from "@/features/workspace/client-activities/constants/activityOptions";
import type { ActivityKind, ActivityRows } from "@/features/workspace/client-activities/types/components";
import { PanelHeading } from "@/shared/components/PanelHeading";
import { UnderlineTabs } from "@/shared/components/UnderlineTabs";
import { Button } from "@/shared/ui/button";

type ActivityBlockHeadingProps = {
  isPortal: boolean;
  activeKind: ActivityKind;
  onKindChange: (kind: ActivityKind) => void;
  /** Counts per type; hidden while loading. */
  rows: ActivityRows | null;
  canEdit: boolean;
  onCreate: () => void;
};

/** Panel title, the Tasks / Meetings / Calls tabs with counts, and the New button. */
export function ActivityBlockHeading({ isPortal, activeKind, onKindChange, rows, canEdit, onCreate }: ActivityBlockHeadingProps) {
  const singular = ACTIVITY_TABS.find((tab) => tab.kind === activeKind)?.singular ?? "";

  return (
    <PanelHeading
      icon={Activity}
      title={isPortal ? "Activities" : "Client Activities"}
      action={
        <div className="flex flex-wrap items-center gap-2">
          <UnderlineTabs
            label="Activity type"
            value={activeKind}
            onChange={onKindChange}
            options={ACTIVITY_TABS.map((tab) => ({ value: tab.kind, label: tab.label, count: rows?.[tab.kind].length }))}
          />
          {canEdit ? (
            <Button className="h-10" onClick={onCreate}>
              <Plus aria-hidden="true" />
              New {singular}
            </Button>
          ) : null}
        </div>
      }
    />
  );
}
