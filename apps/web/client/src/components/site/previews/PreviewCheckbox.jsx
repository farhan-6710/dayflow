import { m } from "framer-motion";
import { Check } from "lucide-react";

import { PREVIEW_SPRING } from "@/constants/site/previewMotion";
import { cn } from "@/lib/utils";

/** A round task check that fills with the accent when done. */
export default function PreviewCheckbox({ done, className }) {
  return (
    <span
      className={cn(
        "flex size-4 flex-none items-center justify-center rounded-full border transition-colors duration-300",
        done ? "border-chart-1 bg-chart-1 text-card" : "border-muted-foreground/45 bg-transparent",
        className,
      )}
    >
      <m.span initial={false} animate={{ scale: done ? 1 : 0, opacity: done ? 1 : 0 }} transition={PREVIEW_SPRING} className="flex">
        <Check className="size-2.5" strokeWidth={3.5} aria-hidden="true" />
      </m.span>
    </span>
  );
}
