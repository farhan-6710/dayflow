import PageBanner from "@/components/site/layout/PageBanner";
import CtaSection from "@/components/site/home/CtaSection";
import FaqSection from "@/components/site/home/FaqSection";
import PortalsSection from "@/components/site/home/PortalsSection";
import ProcessSection from "@/components/site/home/ProcessSection";
import UseCasesSection from "@/components/site/home/UseCasesSection";
import { useSiteTitle } from "@/hooks/site/useSiteTitle";

// Public website: how it works
export default function HowItWorksPage() {
  useSiteTitle("How it works");
  return (
    <>
      <PageBanner title="How it works" />
      <ProcessSection />
      <PortalsSection />
      <UseCasesSection />
      <FaqSection />
      <CtaSection tone="paper" />
    </>
  );
}
