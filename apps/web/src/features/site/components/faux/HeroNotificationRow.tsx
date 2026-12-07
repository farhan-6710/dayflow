import { m } from "framer-motion";
import type { LucideIcon } from "lucide-react";

import { FAUX_EASE } from "@/features/site/constants/fauxMotion";

export type HeroNotice = { icon: LucideIcon; title: string; meta: string };

/** One faux notification that grows in on arrival and collapses on exit. */
export function HeroNotificationRow({ notice }: { notice: HeroNotice }) {
  const Icon = notice.icon;
  return (
    <m.div
      initial={{ height: 0, opacity: 0 }}
      animate={{ height: "auto", opacity: 1 }}
      exit={{ height: 0, opacity: 0 }}
      transition={{ height: { duration: 0.5, ease: FAUX_EASE }, opacity: { duration: 0.3 } }}
      className="overflow-hidden"
    >
      <div className="pb-2">
        <div className="flex items-center gap-3 rounded-xl border border-border bg-popover p-3 text-left shadow-lg">
          <span className="flex size-8 flex-none items-center justify-center rounded-lg bg-chart-1/12 text-chart-1">
            <Icon className="size-4" />
          </span>
          <div className="min-w-0">
            <div className="truncate text-[13px] leading-[1.3] text-foreground">{notice.title}</div>
            <div className="truncate text-xs leading-[1.3] text-muted-foreground">{notice.meta}</div>
          </div>
        </div>
      </div>
    </m.div>
  );
}
