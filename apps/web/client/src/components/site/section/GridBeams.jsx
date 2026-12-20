import { useEffect, useRef } from "react";
import { useReducedMotion } from "framer-motion";

import { startGridBeams } from "@/utils/site/gridBeams";
import { cn } from "@/lib/utils";

/**
 * Orange beams running along a `GridBackground`'s lines and zigzagging at the crossings. Give it the same
 * cell size as the grid it sits on. Nothing is drawn under reduced motion.
 */
export default function GridBeams({ config, className }) {
  const canvasRef = useRef(null);
  const reduced = useReducedMotion();

  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas || reduced) return;
    return startGridBeams(canvas, config);
  }, [config, reduced]);

  return (
    <canvas
      ref={canvasRef}
      aria-hidden="true"
      className={cn("pointer-events-none absolute inset-0 size-full", className)}
      style={{ maskImage: config.mask, WebkitMaskImage: config.mask }}
    />
  );
}
