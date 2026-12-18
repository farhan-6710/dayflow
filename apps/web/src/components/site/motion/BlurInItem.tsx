import type { HTMLAttributes } from "react";

import BlurInAppear from "@/components/site/motion/BlurInAppear";

type BlurInItemProps = HTMLAttributes<HTMLLIElement> & { delay?: number };

/** Same reveal for list items, so lists keep valid markup. */
export default function BlurInItem({ delay = 0, ...props }: BlurInItemProps) {
  return <BlurInAppear as="li" delay={delay} duration={0.7} y={24} {...props} />;
}
