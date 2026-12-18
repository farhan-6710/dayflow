import UseCasesCarousel from "@/components/site/home/UseCasesCarousel";
import BlurIn from "@/components/site/motion/BlurIn";
import PageSection from "@/components/site/section/PageSection";
import SectionIntro from "@/components/site/section/SectionIntro";
import { FLOATING_ICONS } from "@/constants/site/floatingIcons";
import { USE_CASE_ITEMS, USE_CASES } from "@/constants/site/homeContent";

/** Eatrrite's testimonials layout, showing how different freelancers use DayFlow. */
export default function UseCasesSection() {
  return (
    <PageSection id="use-cases" tone="paper" icons={FLOATING_ICONS.useCases} defer>
      <SectionIntro eyebrow={USE_CASES.pill} title={USE_CASES.title} accent={USE_CASES.accent} lead={USE_CASES.lead} count={USE_CASE_ITEMS.length} />
      <BlurIn delay={0.12} className="mt-4">
        <UseCasesCarousel />
      </BlurIn>
    </PageSection>
  );
}
