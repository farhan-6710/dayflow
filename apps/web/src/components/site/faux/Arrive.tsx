import type { ReactNode } from "react";
import { m } from "framer-motion";

import { FAUX_EASE } from "@/constants/site/fauxMotion";
import { cn } from "@/lib/utils";

/** A row that opens its own height as it arrives, carrying the rows below it down. */
export default function Arrive({ show, children, className }: { show: boolean; children: ReactNode; className?: string }) {
  return (
    <m.div
      initial={false}
      animate={show ? { height: "auto", opacity: 1 } : { height: 0, opacity: 0 }}
      transition={{ height: { duration: 0.5, ease: FAUX_EASE }, opacity: { duration: 0.35, delay: show ? 0.12 : 0 } }}
      className={cn("overflow-hidden", className)}
      aria-hidden={!show}
    >
      {children}
    </m.div>
  );
}
