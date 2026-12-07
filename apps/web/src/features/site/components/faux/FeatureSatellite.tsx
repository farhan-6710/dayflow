import { m } from "framer-motion";

import { FeatureSatelliteBody } from "@/features/site/components/faux/FeatureSatelliteBody";
import { useFauxTimeline } from "@/features/site/components/faux/useFauxTimeline";
import { FAUX_EASE } from "@/features/site/constants/fauxMotion";

/** The satellite waits for the chapter's screenshot to rise in first. */
const HOLDS = [650, 1100] as const;

/** How each card enters: the calendar task drops in and settles like a dragged chip, the rest rise. */
function entrance(slug: string, shown: boolean) {
  if (slug === "calendar") return shown ? { opacity: 1, y: 0, rotate: 0 } : { opacity: 0, y: -22, rotate: -4 };
  return shown ? { opacity: 1, y: 0, rotate: 0 } : { opacity: 0, y: 16, rotate: 0 };
}

/**
 * A small faux card straddling the top-right corner of a feature chapter's screenshot: the one thing that
 * part of the workspace does, arriving just after the screenshot.
 */
export function FeatureSatellite({ slug }: { slug: string }) {
  const { ref, step } = useFauxTimeline(HOLDS);

  return (
    <div ref={ref} aria-hidden="true" className="pointer-events-none absolute -top-6 right-3 z-10 w-[min(17rem,calc(100%-1.5rem))] sm:right-6">
      <m.div
        initial={false}
        animate={entrance(slug, step >= 1)}
        transition={{ duration: 0.65, ease: FAUX_EASE }}
        className="rounded-xl border border-border bg-popover p-3.5 shadow-lg"
      >
        <FeatureSatelliteBody slug={slug} step={step} />
      </m.div>
    </div>
  );
}
