import UnderlineTabs from "@/components/shared/UnderlineTabs";
import { ACTIVE_STATUS_FILTERS, type ActiveStatusFilterId } from "@/constants/shared/activeStatusFilter";

type ActiveStatusTabsProps = {
  value: ActiveStatusFilterId;
  onChange: (value: ActiveStatusFilterId) => void;
  labels: Record<ActiveStatusFilterId, string>;
  /** Left out while loading, so the tabs never show a false zero. */
  counts?: Record<ActiveStatusFilterId, number>;
};

export default function ActiveStatusTabs({ value, onChange, labels, counts }: ActiveStatusTabsProps) {
  return (
    <UnderlineTabs
      label="Filter by status"
      value={value}
      onChange={onChange}
      options={ACTIVE_STATUS_FILTERS.map((filter) => ({ value: filter, label: labels[filter], count: counts?.[filter] }))}
    />
  );
}
