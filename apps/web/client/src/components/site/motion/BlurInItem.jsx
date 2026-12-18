import BlurInAppear from "@/components/site/motion/BlurInAppear";

/** Same reveal for list items, so lists keep valid markup. */
export default function BlurInItem({ delay = 0, ...props }) {
  return <BlurInAppear as="li" delay={delay} duration={0.7} y={24} {...props} />;
}
