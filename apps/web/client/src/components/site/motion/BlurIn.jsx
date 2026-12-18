import BlurInAppear from "@/components/site/motion/BlurInAppear";

// immediate: reveal on mount rather than when scrolled into view (above-the-fold content).
export default function BlurIn({ delay = 0, duration = 0.7, y = 24, immediate, ...props }) {
  return <BlurInAppear delay={delay} duration={duration} y={y} immediate={immediate} {...props} />;
}
