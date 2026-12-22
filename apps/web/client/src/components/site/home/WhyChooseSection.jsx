import WhyChooseGrid from "@/components/site/home/WhyChooseGrid";
import PageSection from "@/components/site/section/PageSection";
import SectionIntro from "@/components/site/section/SectionIntro";
import { FLOATING_ICONS } from "@/constants/site/floatingIcons";
import { WHY } from "@/constants/site/homeContent";

/** Why DayFlow: the heading over a grid of small product previews, one tile per reason. */
export default function WhyChooseSection() {
  return (
    <PageSection id="why-dayflow" tone="card" icons={FLOATING_ICONS.why} defer>
      <SectionIntro eyebrow={WHY.pill} title={WHY.title} accent={WHY.accent} />
      <WhyChooseGrid />
    </PageSection>
  );
}
