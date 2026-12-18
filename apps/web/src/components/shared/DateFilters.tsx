import DateFiltersBar from "@/components/shared/DateFiltersBar";
import DateFiltersCompact from "@/components/shared/DateFiltersCompact";
import { useMediaQuery } from "@/hooks/shared/useMediaQuery";
import type { DateFilter } from "@/types/shared/dateFilters";

type DateFiltersProps = {
  filter: DateFilter;
  onChange: (filter: DateFilter) => void;
};

// Dropdown and date button on phones, a bar of buttons on wider screens
export default function DateFilters({ filter, onChange }: DateFiltersProps) {
  const isPhone = useMediaQuery("not all and (min-width: 641px)");

  return isPhone ? (
    <DateFiltersCompact filter={filter} onChange={onChange} />
  ) : (
    <DateFiltersBar filter={filter} onChange={onChange} />
  );
}
