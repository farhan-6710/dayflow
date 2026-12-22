import { format } from "date-fns";
import { ListFilter } from "lucide-react";

import DateFilterButton, { DATE_FILTER_MARK } from "@/components/shared/DateFilterButton";
import DateRangePicker from "@/components/shared/DateRangePicker";
import OptionDropdown from "@/components/shared/OptionDropdown";
import FadeIn from "@/components/shared/FadeIn";
import { DATE_FILTER_PERIODS } from "@/constants/shared/dateFilters";
import { useMediaQuery } from "@/hooks/shared/useMediaQuery";
import { cn } from "@/lib/utils";
import { formatDateFilterLabel } from "@/utils/shared/dateFiltersUtils";

const ALL = "all";
const PERIOD_OPTIONS = [
  { value: ALL, label: "All" },
  ...DATE_FILTER_PERIODS.map((period) => ({ value: period.id, label: period.label })),
];

// Dropdown and date button on phones, a bar of buttons on wider screens
export default function DateFilters({ filter, onChange }) {
  const isPhone = useMediaQuery("not all and (min-width: 641px)");
  const isRange = filter.mode === "range";
  const label = formatDateFilterLabel(filter);
  const activePeriod = filter.mode === "period" ? filter.period : null;

  // The dropdown is empty while a custom range is applied
  let selected = "";
  if (filter.mode === "all") selected = ALL;
  if (activePeriod) selected = activePeriod;

  const selectPeriod = (value) => {
    const period = DATE_FILTER_PERIODS.find((item) => item.id === value);
    onChange(period ? { mode: "period", period: period.id } : { mode: "all" });
  };

  // Phones: a period dropdown and the date range button, side by side
  if (isPhone) {
    return (
      <FadeIn
        role="group"
        aria-label={`Date filter: ${label}`}
        className={cn("grid w-full gap-2", isRange ? "grid-cols-[minmax(0,1fr)_auto]" : "grid-cols-2")}
      >
        <OptionDropdown
          label="Period"
          icon={isRange ? undefined : ListFilter}
          value={selected}
          placeholder="Custom"
          options={PERIOD_OPTIONS}
          onChange={selectPeriod}
          menuClassName="min-w-44"
        />
        <DateRangePicker
          fullWidth
          label={isRange ? `${format(filter.from, "MMM d")} – ${format(filter.to, "MMM d")}` : "Date range"}
          filter={filter}
          onChange={onChange}
        />
      </FadeIn>
    );
  }

  // Wider screens: the buttons in a row
  return (
    <FadeIn
      role="group"
      aria-label={`Date filter: ${label}`}
      className="flex w-fit max-w-full flex-wrap items-center gap-1.5 rounded-xl border border-border bg-card p-1.5"
    >
      <DateFilterButton label="All" active={filter.mode === "all"} onClick={() => onChange({ mode: "all" })} />
      {/* Clicking the active period again goes back to "All" */}
      {DATE_FILTER_PERIODS.map((period) => (
        <DateFilterButton
          key={period.id}
          label={period.label}
          active={period.id === activePeriod}
          onClick={() =>
            onChange(period.id === activePeriod ? { mode: "all" } : { mode: "period", period: period.id })
          }
        />
      ))}
      <span aria-hidden="true" className="mx-1 hidden h-5 w-px bg-border sm:block" />
      <DateRangePicker markId={DATE_FILTER_MARK} label={isRange ? label : "Date range"} filter={filter} onChange={onChange} />
    </FadeIn>
  );
}
