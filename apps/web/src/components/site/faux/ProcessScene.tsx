import ClientsScene from "@/components/site/faux/ClientsScene";
import PlanScene from "@/components/site/faux/PlanScene";
import PortalScene from "@/components/site/faux/PortalScene";
import SignUpScene from "@/components/site/faux/SignUpScene";

const SCENES = [SignUpScene, ClientsScene, PlanScene, PortalScene];

/** The tiny scene for working-process step `index`; `step` advances its animation. */
export default function ProcessScene({ index, step }: { index: number; step: number }) {
  const Scene = SCENES[index] ?? SignUpScene;
  return <Scene step={step} />;
}
