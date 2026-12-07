import { PillTabs } from "@/shared/components/PillTabs";
import { ACTIVE_STATUS_FILTERS, type ActiveStatusFilterId } from "@/shared/constants/activeStatusFilter";

type ActiveStatusTabsProps = {
  value: ActiveStatusFilterId;
  onChange: (value: ActiveStatusFilterId) => void;
  labels: Record<ActiveStatusFilterId, string>;
  /** Left out while loading, so the tabs never show a false zero. */
  counts?: Record<ActiveStatusFilterId, number>;
};

/* Dates */

export function ActiveStatusTabs({ value, onChange, labels, counts }: ActiveStatusTabsProps) {
  return (
    <PillTabs
      label="Filter by status"
      value={value}
      onChange={(next) => onChange(next as ActiveStatusFilterId)}
      options={ACTIVE_STATUS_FILTERS.map((filter) => ({ value: filter, label: labels[filter], count: counts?.[filter] }))}
    />
  );
}
