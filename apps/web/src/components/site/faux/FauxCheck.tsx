import { m } from "framer-motion";
import { Check } from "lucide-react";

import { FAUX_SPRING } from "@/constants/site/fauxMotion";
import { cn } from "@/lib/utils";

/** A round task check that fills with the accent when done. */
export default function FauxCheck({ done, className }: { done: boolean; className?: string }) {
  return (
    <span
      className={cn(
        "flex size-4 flex-none items-center justify-center rounded-full border transition-colors duration-300",
        done ? "border-chart-1 bg-chart-1 text-card" : "border-muted-foreground/45 bg-transparent",
        className,
      )}
    >
      <m.span initial={false} animate={{ scale: done ? 1 : 0, opacity: done ? 1 : 0 }} transition={FAUX_SPRING} className="flex">
        <Check className="size-2.5" strokeWidth={3.5} aria-hidden="true" />
      </m.span>
    </span>
  );
}
