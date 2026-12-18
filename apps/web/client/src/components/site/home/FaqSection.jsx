import FaqPicker from "@/components/site/home/FaqPicker";
import BlurIn from "@/components/site/motion/BlurIn";
import PageSection from "@/components/site/section/PageSection";
import SectionIntro from "@/components/site/section/SectionIntro";
import { FAQ, FAQ_ITEMS } from "@/constants/site/faqContent";
import { FLOATING_ICONS } from "@/constants/site/floatingIcons";
import DayflowImage from "@/components/shared/DayflowImage";

/** Illustration, heading with count, then the question picker. */
export default function FaqSection() {
  return (
    <PageSection id="faqs" tone="card" icons={FLOATING_ICONS.faq} defer>
      <div className="grid items-end gap-8 lg:grid-cols-[auto_1fr] lg:gap-12">
        <BlurIn className="mx-auto w-40 sm:w-48 lg:mx-0">
          <DayflowImage name="icon-empty-search" className="h-auto w-full" />
        </BlurIn>
        <SectionIntro eyebrow={FAQ.pill} title={FAQ.title} accent={FAQ.accent} count={FAQ_ITEMS.length} />
      </div>
      <BlurIn delay={0.12} className="mt-10">
        <FaqPicker items={FAQ_ITEMS} />
      </BlurIn>
    </PageSection>
  );
}
