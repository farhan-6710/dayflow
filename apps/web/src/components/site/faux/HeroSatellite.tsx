import type { ReactNode } from "react";
import { m } from "framer-motion";

import { FAUX_EASE } from "@/constants/site/fauxMotion";

export default function HeroSatellite({ children, className, delay }: { children: ReactNode; className: string; delay: number }) {
  return (
    <m.div
      initial={{ opacity: 0, y: 14 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.7, ease: FAUX_EASE, delay }}
      className={className}
    >
      {children}
    </m.div>
  );
}
