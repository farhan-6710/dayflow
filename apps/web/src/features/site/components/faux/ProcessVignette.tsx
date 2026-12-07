import { useMemo } from "react";

import { ProcessScene } from "@/features/site/components/faux/ProcessScenes";
import { useFauxTimeline } from "@/features/site/components/faux/useFauxTimeline";

/** Each step's vignette starts a little after the one before it, so the row plays left to right. */
const STEP_DELAY_MS = 450;

/** Working process: a tiny faux scene for step `index`, played once as the row scrolls in. */
export function ProcessVignette({ index }: { index: number }) {
  const holds = useMemo(() => [300 + index * STEP_DELAY_MS, 900], [index]);
  const { ref, step } = useFauxTimeline(holds);

  return (
    <div ref={ref} aria-hidden="true" className="flex h-32 items-center rounded-md border border-border bg-background px-3">
      <ProcessScene index={index} step={step} />
    </div>
  );
}
