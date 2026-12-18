import { useEffect, useState } from "react";
import { animate } from "framer-motion";

import { FAUX_EASE } from "@/constants/site/fauxMotion";

/** Whole numbers counting up to `to` once `run` turns on. */
export default function SatelliteCountUp({ to, run }: { to: number; run: boolean }) {
  const [value, setValue] = useState(run ? to : 0);
  useEffect(() => {
    if (!run) return;
    const controls = animate(0, to, { duration: 1.1, ease: FAUX_EASE, onUpdate: (latest) => setValue(Math.round(latest)) });
    return () => controls.stop();
  }, [run, to]);
  return <span className="tabular-nums">{value}</span>;
}
