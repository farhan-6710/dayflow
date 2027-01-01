import UnderlineTabs from "@/components/shared/UnderlineTabs";

const ACTIVE_STATUS_FILTERS = [
  { value: "all", label: "All" },
  { value: "active", label: "Active" },
  { value: "inactive", label: "Inactive" },
];

// "All", "Active" and "Inactive" above a table
// counts: left out while loading, so the tabs never show a false zero.
export default function ActiveStatusTabs({ value, onChange, counts }) {
  return (
    <UnderlineTabs
      label="Filter by status"
      value={value}
      onChange={onChange}
      options={ACTIVE_STATUS_FILTERS.map((filter) => ({ ...filter, count: counts?.[filter.value] }))}
    />
  );
}
