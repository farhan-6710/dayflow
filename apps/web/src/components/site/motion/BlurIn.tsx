import type { HTMLAttributes } from "react";

import BlurInAppear from "@/components/site/motion/BlurInAppear";

type BlurInProps = HTMLAttributes<HTMLDivElement> & {
  delay?: number;
  duration?: number;
  y?: number;
  /** Reveal on mount rather than when scrolled into view (above-the-fold content). */
  immediate?: boolean;
};

export default function BlurIn({ delay = 0, duration = 0.7, y = 24, immediate, ...props }: BlurInProps) {
  return <BlurInAppear delay={delay} duration={duration} y={y} immediate={immediate} {...props} />;
}
