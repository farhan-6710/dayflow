import { m } from "framer-motion";

import { FAUX_EASE } from "@/constants/site/previewMotion";

export default function HeroFloatingCard({ children, className, delay }) {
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
