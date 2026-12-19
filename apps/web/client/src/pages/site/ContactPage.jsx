import PageBanner from "@/components/site/layout/PageBanner";
import ContactSection from "@/components/site/home/ContactSection";
import CtaSection from "@/components/site/home/CtaSection";
import FaqSection from "@/components/site/home/FaqSection";
import { useSiteTitle } from "@/hooks/site/useSiteTitle";

// Public website: contact
export default function ContactPage() {
  useSiteTitle("Contact");
  return (
    <>
      <PageBanner title="Contact" />
      <ContactSection />
      <FaqSection />
      <CtaSection tone="paper" />
    </>
  );
}
