import PortalTabs from "@/components/site/home/PortalTabs";
import PageSection from "@/components/site/section/PageSection";
import SectionIntro from "@/components/site/section/SectionIntro";
import { FLOATING_ICONS } from "@/constants/site/floatingIcons";

/** Two portals, centred heading over the tabs (eatrrite's programs section). */
export default function PortalsSection({ tone = "card" }: { tone?: "card" | "paper" }) {
  return (
    <PageSection id="portals" tone={tone} icons={FLOATING_ICONS.portals}>
      <SectionIntro
        eyebrow="Two portals"
        title="One for you, one for every client"
        accent="every client"
        lead="Run the work from your workspace while each client follows along in a portal of their own."
        center
      />
      <PortalTabs />
    </PageSection>
  );
}
