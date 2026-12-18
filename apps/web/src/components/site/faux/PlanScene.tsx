import { m } from "framer-motion";

import { FAUX_SPRING } from "@/constants/site/fauxMotion";
import { cn } from "@/lib/utils";

const WEEK = ["M", "T", "W", "T", "F"];

const DROP_DAY = 2;

export default function PlanScene({ step }: { step: number }) {
  return (
    <div className="grid w-full grid-cols-5 gap-1">
      {WEEK.map((day, index) => (
        <div key={`${day}-${index}`} className="flex h-20 flex-col items-center gap-1.5 rounded-md bg-card pt-1.5">
          <span className="text-[11px] text-muted-foreground">{day}</span>
          {index === DROP_DAY ? (
            <m.span
              initial={false}
              animate={step >= 1 ? { opacity: 1, y: 0, scale: 1 } : { opacity: 0, y: -18, scale: 1.08 }}
              transition={FAUX_SPRING}
              className="h-7 w-[calc(100%-0.5rem)] rounded-sm border-l-2 border-chart-1 bg-chart-1/15"
            />
          ) : (
            <span className={cn("h-1.5 rounded-full bg-muted-foreground/15", index % 2 ? "w-3/5" : "w-2/5")} />
          )}
        </div>
      ))}
    </div>
  );
}
