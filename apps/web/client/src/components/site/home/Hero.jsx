import { useState } from "react";
import { ArrowRight } from "lucide-react";

import HeroBadge from "@/components/site/home/HeroBadge";
import HeroScreenTabs from "@/components/site/home/HeroScreenTabs";
import HeroScreenWindow from "@/components/site/home/HeroScreenWindow";
import BlurIn from "@/components/site/motion/BlurIn";
import GridBackground from "@/components/site/section/GridBackground";
import GridBeams from "@/components/site/section/GridBeams";
import SiteLinkButton from "@/components/site/section/SiteLinkButton";
import { Tabs } from "@/components/ui/tabs";
import AccentText from "@/components/site/section/AccentText";
import { BRAND_DESCRIPTION, brandManifest } from "@/constants/brand/brandManifest";
import { CLIENT_PORTAL_DASHBOARD_PATH } from "@/constants/routes/clientPortalRoutes";
import { WORKSPACE_DASHBOARD_PATH } from "@/constants/routes/workspaceRoutes";
import { HERO_BEAMS } from "@/constants/site/heroBeams";
import { SITE_SCREEN_ORDER } from "@/constants/site/siteScreens";
import { TAGLINE } from "@/constants/site/homeContent";

function isScreenId(value) {
  return (SITE_SCREEN_ORDER).includes(value);
}

/** The tagline with its last word in the accent and a hand-drawn underline that draws itself in. */
function HeroHeadline() {
  return (
    <h1 className="m-0 max-w-4xl font-heading text-[clamp(40px,7vw,80px)] leading-[1.05] tracking-tight text-balance">
      {TAGLINE.lead}{" "}
      <AccentText delay={0.75}>{TAGLINE.accent}</AccentText>
    </h1>
  );
}

/**
 * Centered hero: a badge, the tagline with an accent word, both portals, then tabs that switch the
 * workspace window. A warm light falls from the top-left, and orange beams run along the grid lines.
 */
export default function Hero() {
  const [screen, setScreen] = useState(SITE_SCREEN_ORDER[0]);

  return (
    <section className="relative overflow-hidden border-b border-border bg-background pt-14 lg:pt-20">
      <div aria-hidden="true" className="hero-shine pointer-events-none absolute inset-0" />
      <GridBackground cellSize={HERO_BEAMS.cellSize} />
      <GridBeams config={HERO_BEAMS} />

      <Tabs value={screen} onValueChange={(value) => isScreenId(value) && setScreen(value)} className="relative block">
        <div className="site-container relative flex flex-col items-center text-center">
          <BlurIn immediate>
            <HeroBadge />
          </BlurIn>
          <BlurIn immediate delay={0.05} className="mt-7">
            <HeroHeadline />
          </BlurIn>
          <BlurIn immediate delay={0.15}>
            <p className="mx-auto mt-7 mb-0 max-w-2xl text-lg text-muted-foreground text-pretty">{BRAND_DESCRIPTION}</p>
          </BlurIn>
          <BlurIn immediate delay={0.25} className="mt-9 flex flex-wrap justify-center gap-3">
            <SiteLinkButton to={WORKSPACE_DASHBOARD_PATH} size="xl" className="group">
              Open Workspace
              <ArrowRight className="size-4 transition-transform duration-300 group-hover:translate-x-1" aria-hidden="true" />
            </SiteLinkButton>
            <SiteLinkButton to={CLIENT_PORTAL_DASHBOARD_PATH} variant="outline" size="xl">{brandManifest.portals.client.name}</SiteLinkButton>
          </BlurIn>
          <BlurIn immediate delay={0.35} className="mt-12 flex max-w-full justify-center">
            <HeroScreenTabs active={screen} />
          </BlurIn>
        </div>
        <BlurIn immediate delay={0.45} y={40} duration={0.95} className="site-container relative mt-10">
          <HeroScreenWindow />
        </BlurIn>
      </Tabs>
    </section>
  );
}
