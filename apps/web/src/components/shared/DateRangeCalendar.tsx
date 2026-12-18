import type { DateRange } from "react-day-picker";

import { Button } from "@/components/ui/button";
import { Calendar } from "@/components/ui/calendar";
import { useMediaQuery } from "@/hooks/shared/useMediaQuery";

type DateRangeCalendarProps = {
  range: DateRange | undefined;
  onChange: (range: DateRange | undefined) => void;
  onApply: () => void;
  onCancel: () => void;
};

// The calendar inside the date range picker, with Cancel and Apply under it
export default function DateRangeCalendar({ range, onChange, onApply, onCancel }: DateRangeCalendarProps) {
  const isWide = useMediaQuery("(min-width: 768px)");

  return (
    <>
      <Calendar
        mode="range"
        selected={range}
        defaultMonth={range?.from}
        numberOfMonths={isWide ? 2 : 1}
        onSelect={onChange}
      />
      <div className="flex flex-wrap items-center justify-between gap-2 border-t border-border p-3">
        <p className="text-xs text-muted-foreground">Pick a start and end date.</p>
        <div className="flex items-center gap-2">
          <Button variant="ghost" onClick={onCancel}>
            Cancel
          </Button>
          <Button onClick={onApply} disabled={!range?.from}>
            Apply
          </Button>
        </div>
      </div>
    </>
  );
}
