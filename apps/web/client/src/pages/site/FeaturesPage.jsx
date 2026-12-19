import PageBanner from "@/components/site/layout/PageBanner";
import CtaSection from "@/components/site/home/CtaSection";
import FeaturesSection from "@/components/site/home/FeaturesSection";
import PortalsSection from "@/components/site/home/PortalsSection";
import WhyChooseSection from "@/components/site/home/WhyChooseSection";
import { useSiteTitle } from "@/hooks/site/useSiteTitle";

// Public website: features
export default function FeaturesPage() {
  useSiteTitle("Features");
  return (
    <>
      <PageBanner title="Features" />
      <FeaturesSection showCta={false} />
      <WhyChooseSection />
      <PortalsSection tone="paper" />
      <CtaSection />
    </>
  );
}
