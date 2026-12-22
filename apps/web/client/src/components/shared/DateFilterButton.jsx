import SlidingTabIndicator from "@/components/shared/SlidingTabIndicator";
import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";

/** The pill behind the chosen date filter slides between all of them, also to a date range. */
export const DATE_FILTER_MARK = "date-filter";

// One choice of the date filter
export default function DateFilterButton({ label, active, onClick }) {
  return (
    <Button
      type="button"
      variant="ghost"
      size="sm"
      aria-pressed={active}
      onClick={onClick}
      className={cn(
        "relative isolate h-8 shrink-0 rounded-md px-3 text-sm whitespace-nowrap transition-colors duration-250 outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50",
        "hover:text-inherit dark:hover:bg-accent",
        active
          ? "text-primary-foreground hover:bg-transparent! hover:text-primary-foreground"
          : "hover:bg-accent",
      )}
    >
      {active && <SlidingTabIndicator id={DATE_FILTER_MARK} className="bg-primary" />}
      {label}
    </Button>
  );
}
