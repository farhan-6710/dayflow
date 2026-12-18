import { m } from "framer-motion";
import { Send } from "lucide-react";

import { FAUX_EASE, FAUX_SPRING } from "@/constants/site/fauxMotion";
import { cn } from "@/lib/utils";

export default function PortalScene({ step }: { step: number }) {
  const on = step >= 1;
  return (
    <div className="grid w-full gap-2">
      <div className="flex items-center gap-2 rounded-md bg-card px-2.5 py-2">
        <span className="text-[13px] text-foreground">Portal access</span>
        <span className={cn("relative ml-auto h-5 w-9 rounded-full transition-colors duration-300", on ? "bg-chart-1" : "bg-muted")}>
          <m.span
            initial={false}
            animate={{ x: on ? 16 : 0 }}
            transition={FAUX_SPRING}
            className="absolute top-0.5 left-0.5 size-4 rounded-full bg-card shadow-sm"
          />
        </span>
      </div>
      <m.div
        initial={false}
        animate={step >= 2 ? { opacity: 1, y: 0 } : { opacity: 0, y: 6 }}
        transition={{ duration: 0.45, ease: FAUX_EASE }}
        className="flex items-center gap-1.5 px-1 text-xs text-muted-foreground"
      >
        <Send className="size-3.5 text-chart-1" />
        Invite sent to sam@pine.co
      </m.div>
    </div>
  );
}
