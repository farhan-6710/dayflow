import AccentText from "@/components/site/section/AccentText";
import { TAGLINE } from "@/constants/site/homeContent";

/** The tagline with its last word in the accent and a hand-drawn underline that draws itself in. */
export default function HeroHeadline() {
  return (
    <h1 className="m-0 max-w-4xl font-heading text-[clamp(40px,7vw,80px)] leading-[1.05] tracking-tight text-balance">
      {TAGLINE.lead}{" "}
      <AccentText delay={0.75}>{TAGLINE.accent}</AccentText>
    </h1>
  );
}
