import ClientsScene from "@/components/site/previews/ClientsScene";
import PlanScene from "@/components/site/previews/PlanScene";
import PortalScene from "@/components/site/previews/PortalScene";
import SignUpScene from "@/components/site/previews/SignUpScene";

const SCENES = [SignUpScene, ClientsScene, PlanScene, PortalScene];

/** The tiny scene for working-process step `index`; `step` advances its animation. */
export default function ProcessScene({ index, step }) {
  const Scene = SCENES[index] ?? SignUpScene;
  return <Scene step={step} />;
}
