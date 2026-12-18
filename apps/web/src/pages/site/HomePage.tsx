import CtaSection from "@/components/site/home/CtaSection";
import FaqSection from "@/components/site/home/FaqSection";
import FeaturesSection from "@/components/site/home/FeaturesSection";
import Hero from "@/components/site/home/Hero";
import IntroStrip from "@/components/site/home/IntroStrip";
import Marquee from "@/components/site/home/Marquee";
import ProcessSection from "@/components/site/home/ProcessSection";
import SpotlightSection from "@/components/site/home/SpotlightSection";
import UseCasesSection from "@/components/site/home/UseCasesSection";
import WhyChooseSection from "@/components/site/home/WhyChooseSection";
import { useSiteTitle } from "@/hooks/site/useSiteTitle";

/** Same section order as eatrrite.com's home page, with DayFlow's own hero. */
export default function HomePage() {
  useSiteTitle();
  return (
    <>
      <Hero />
      <IntroStrip />
      <SpotlightSection />
      <Marquee />
      <FeaturesSection />
      <WhyChooseSection />
      <ProcessSection />
      <FaqSection />
      <UseCasesSection />
      <CtaSection />
    </>
  );
}
