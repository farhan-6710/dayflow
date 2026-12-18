import { format } from "date-fns";
import { ListFilter } from "lucide-react";

import DateRangePicker from "@/components/shared/DateRangePicker";
import OptionDropdown from "@/components/shared/OptionDropdown";
import Reveal from "@/components/shared/Reveal";
import { DATE_FILTER_PERIODS } from "@/constants/shared/dateFilters";
import { cn } from "@/lib/utils";
import type { DateFilter } from "@/types/shared/dateFilters";
import { formatDateFilterLabel } from "@/utils/shared/dateFiltersUtils";

const ALL = "all";
const PERIOD_OPTIONS = [
  { value: ALL, label: "All" },
  ...DATE_FILTER_PERIODS.map((period) => ({ value: period.id, label: period.label })),
];

type DateFiltersCompactProps = {
  filter: DateFilter;
  onChange: (filter: DateFilter) => void;
};

// Phone layout: a period dropdown and the date range button, side by side
export default function DateFiltersCompact({ filter, onChange }: DateFiltersCompactProps) {
  const isRange = filter.mode === "range";

  // The dropdown is empty while a custom range is applied
  const selected = filter.mode === "period" ? filter.period : filter.mode === "all" ? ALL : "";

  const selectPeriod = (value: string) => {
    const period = DATE_FILTER_PERIODS.find((item) => item.id === value);
    onChange(period ? { mode: "period", period: period.id } : { mode: "all" });
  };

  return (
    <Reveal
      role="group"
      aria-label={`Date filter: ${formatDateFilterLabel(filter)}`}
      className={cn("grid w-full gap-2", isRange ? "grid-cols-[minmax(0,1fr)_auto]" : "grid-cols-2")}
    >
      <OptionDropdown
        label="Period"
        icon={isRange ? undefined : ListFilter}
        value={selected}
        placeholder="Custom"
        options={PERIOD_OPTIONS}
        onChange={selectPeriod}
        className="bg-card"
        menuClassName="min-w-44"
      />
      <DateRangePicker
        fullWidth
        label={isRange ? `${format(filter.from, "MMM d")} – ${format(filter.to, "MMM d")}` : "Date range"}
        filter={filter}
        onChange={onChange}
      />
    </Reveal>
  );
}
