import DateFilterButton, { DATE_FILTER_MARK } from "@/components/shared/DateFilterButton";
import DateRangePicker from "@/components/shared/DateRangePicker";
import Reveal from "@/components/shared/Reveal";
import { DATE_FILTER_PERIODS } from "@/constants/shared/dateFilters";
import { formatDateFilterLabel } from "@/utils/shared/dateFiltersUtils";

// The date filter as buttons in a row
export default function DateFiltersBar({ filter, onChange }) {
  const activePeriod = filter.mode === "period" ? filter.period : null;
  const label = formatDateFilterLabel(filter);

  return (
    <Reveal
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
      <DateRangePicker markId={DATE_FILTER_MARK} label={filter.mode === "range" ? label : "Date range"} filter={filter} onChange={onChange} />
    </Reveal>
  );
}
