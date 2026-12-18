import UnderlineTabs from "@/components/shared/UnderlineTabs";
import { ACTIVE_STATUS_FILTERS } from "@/constants/shared/activeStatusFilter";

// counts: left out while loading, so the tabs never show a false zero.
export default function ActiveStatusTabs({ value, onChange, labels, counts }) {
  return (
    <UnderlineTabs
      label="Filter by status"
      value={value}
      onChange={onChange}
      options={ACTIVE_STATUS_FILTERS.map((filter) => ({ value: filter, label: labels[filter], count: counts?.[filter] }))}
    />
  );
}
