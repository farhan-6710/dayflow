import { useMemo } from "react";

import ProcessScene from "@/components/site/previews/ProcessScene";
import { usePreviewSteps } from "@/hooks/site/usePreviewSteps";

/** Each step's preview starts a little after the one before it, so the row plays left to right. */
const STEP_DELAY_MS = 450;

/** Working process: a tiny preview scene for step `index`, played once as the row scrolls in. */
export default function ProcessStepPreview({ index }) {
  const holds = useMemo(() => [300 + index * STEP_DELAY_MS, 900], [index]);
  const { ref, step } = usePreviewSteps(holds);

  return (
    <div ref={ref} aria-hidden="true" className="flex h-32 items-center rounded-md border border-border bg-background px-3">
      <ProcessScene index={index} step={step} />
    </div>
  );
}
