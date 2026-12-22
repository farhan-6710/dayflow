import { useMemo } from "react";

import ClientsScene from "@/components/site/previews/ClientsScene";
import PlanScene from "@/components/site/previews/PlanScene";
import PortalScene from "@/components/site/previews/PortalScene";
import SignUpScene from "@/components/site/previews/SignUpScene";
import { usePreviewSteps } from "@/hooks/site/usePreviewSteps";

/** Each step's preview starts a little after the one before it, so the row plays left to right. */
const STEP_DELAY_MS = 450;

const SCENES = [SignUpScene, ClientsScene, PlanScene, PortalScene];

/** The tiny scene for working-process step `index`; `step` advances its animation. */
function ProcessScene({ index, step }) {
  const Scene = SCENES[index] ?? SignUpScene;
  return <Scene step={step} />;
}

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
