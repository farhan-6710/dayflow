import FeaturesScroll from "@/components/site/home/FeaturesScroll";
import PageSection from "@/components/site/section/PageSection";
import { FLOATING_ICONS } from "@/constants/site/floatingIcons";

/** Our Features: sticky editorial rail and scroll-revealed chapters (eatrrite's "Our Programs"). */
export default function FeaturesSection({ showCta = true }: { showCta?: boolean }) {
  return (
    <PageSection tone="paper" icons={FLOATING_ICONS.features} className="py-16 lg:py-24">
      <FeaturesScroll showCta={showCta} />
    </PageSection>
  );
}
