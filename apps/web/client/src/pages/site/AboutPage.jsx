import PageBanner from "@/components/site/layout/PageBanner";
import CtaSection from "@/components/site/home/CtaSection";
import Marquee from "@/components/site/home/Marquee";
import SpotlightSection from "@/components/site/home/SpotlightSection";
import UseCasesSection from "@/components/site/home/UseCasesSection";
import WhyChooseSection from "@/components/site/home/WhyChooseSection";
import { useSiteTitle } from "@/hooks/site/useSiteTitle";
import { BRAND_NAME } from "@/constants/brand/brandManifest";

// Public website: about
export default function AboutPage() {
  useSiteTitle("About");
  return (
    <>
      <PageBanner title={`About ${BRAND_NAME}`} crumb="About" />
      <SpotlightSection />
      <Marquee />
      <WhyChooseSection />
      <UseCasesSection />
      <CtaSection />
    </>
  );
}
