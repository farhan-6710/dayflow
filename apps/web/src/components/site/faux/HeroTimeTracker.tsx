import { m } from "framer-motion";
import { Pause } from "lucide-react";

function formatClock(totalSeconds: number) {
  const hours = Math.floor(totalSeconds / 3600);
  const minutes = Math.floor((totalSeconds % 3600) / 60);
  const seconds = totalSeconds % 60;
  return [hours, minutes, seconds].map((part) => String(part).padStart(2, "0")).join(":");
}

/** The hero's faux time tracker, showing `seconds` as hh:mm:ss. */
export default function HeroTimeTracker({ seconds }: { seconds: number }) {
  return (
    <div className="w-60 rounded-xl border border-border bg-popover p-4 text-left shadow-xl">
      <div className="flex items-center gap-2 text-xs text-muted-foreground">
        <m.span
          className="size-2 rounded-full bg-chart-1"
          animate={{ opacity: [1, 0.35, 1] }}
          transition={{ duration: 1.6, repeat: Infinity }}
        />
        Tracking · Brand refresh
      </div>
      <div className="mt-2 flex items-center justify-between gap-3">
        <span className="font-heading text-3xl leading-none text-foreground tabular-nums">{formatClock(seconds)}</span>
        <span className="flex size-9 flex-none items-center justify-center rounded-full bg-primary text-primary-foreground">
          <Pause className="size-4" fill="currentColor" />
        </span>
      </div>
    </div>
  );
}
