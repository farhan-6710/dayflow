import { useRef, useState } from "react";
import { CalendarRange, X } from "lucide-react";

import DateRangeCalendar from "@/components/shared/DateRangeCalendar";
import SlidingTabIndicator from "@/components/shared/SlidingTabIndicator";
import { Button } from "@/components/ui/button";
import { Popover, PopoverContent, PopoverTrigger } from "@/components/ui/popover";
import { cn } from "@/lib/utils";

// The clear button and the date range button read as one filled control while a range is applied
const ACTIVE_PART_CLASS =
  "rounded-none bg-transparent text-inherit hover:bg-primary-foreground/15 hover:text-inherit focus-visible:ring-inset dark:hover:bg-primary-foreground/15";

// fullWidth: fills its cell as an outlined button, for the phone layout
// markId: the pill slides here from the other date filters
export default function DateRangePicker({ label, filter, onChange, fullWidth = false, markId }) {
  const triggerRef = useRef(null);

  const [open, setOpen] = useState(false);

  // The dates picked in the calendar, not applied yet
  const [range, setRange] = useState();

  const isActive = filter.mode === "range";

  // Start from the applied range each time the calendar opens
  const changeOpen = (nextOpen) => {
    if (nextOpen) setRange(isActive ? { from: filter.from, to: filter.to } : undefined);
    setOpen(nextOpen);
  };

  const applyRange = () => {
    if (!range?.from) return;
    onChange({ mode: "range", from: range.from, to: range.to ?? range.from });
    setOpen(false);
  };

  const clearRange = () => {
    onChange({ mode: "all" });
    setOpen(false);
    // The clear button is about to go, so keep keyboard focus on the date range button
    triggerRef.current?.focus();
  };

  // Before a date is picked, Enter still selects the focused day
  const applyOnEnter = (event) => {
    if (event.key !== "Enter" || !range?.from) return;
    event.preventDefault();
    applyRange();
  };

  return (
    <Popover open={open} onOpenChange={changeOpen}>
      <div
        className={cn(
          "relative isolate flex min-w-0 items-center",
          fullWidth && "w-full",
          isActive && "rounded-md text-primary-foreground",
        )}
      >
        {isActive && (
          <>
            <SlidingTabIndicator id={markId} className="bg-primary" />
            <Button
              variant="ghost"
              size="icon"
              aria-label="Clear date range"
              className={cn(ACTIVE_PART_CLASS, "shrink-0 rounded-l-md", fullWidth ? "size-10" : "size-8")}
              onClick={clearRange}
            >
              <X aria-hidden="true" />
            </Button>
            <span aria-hidden="true" className="h-4 w-px shrink-0 bg-primary-foreground/30" />
          </>
        )}
        <PopoverTrigger asChild>
          <Button
            ref={triggerRef}
            variant={fullWidth && !isActive ? "outline" : "ghost"}
            className={cn(
              "min-w-0 font-normal",
              fullWidth ? "h-10 flex-1 justify-start" : "h-8 rounded-md px-3",
              isActive && cn(ACTIVE_PART_CLASS, "rounded-r-md"),
              isActive && fullWidth && "px-2.5",
            )}
          >
            <CalendarRange
              className={cn(fullWidth && !isActive && "text-muted-foreground", fullWidth && isActive && "hidden")}
              aria-hidden="true"
            />
            <span className="truncate">{label}</span>
          </Button>
        </PopoverTrigger>
      </div>
      <PopoverContent className="w-auto p-0" align="end" onKeyDown={applyOnEnter}>
        <DateRangeCalendar range={range} onChange={setRange} onApply={applyRange} onCancel={() => setOpen(false)} />
      </PopoverContent>
    </Popover>
  );
}
