import { useEffect, useState } from "react";
import { animate } from "framer-motion";

import { PREVIEW_EASE } from "@/constants/site/previewMotion";

/** Whole numbers counting up to `to` once `run` turns on. */
export default function CountUpNumber({ to, run }) {
  const [value, setValue] = useState(run ? to : 0);
  useEffect(() => {
    if (!run) return;
    const controls = animate(0, to, { duration: 1.1, ease: PREVIEW_EASE, onUpdate: (latest) => setValue(Math.round(latest)) });
    return () => controls.stop();
  }, [run, to]);
  return <span className="tabular-nums">{value}</span>;
}
