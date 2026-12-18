import { useRef, useState, type PointerEvent } from "react";
import { ArrowRight } from "lucide-react";

import HeroBadge from "@/components/site/home/HeroBadge";
import HeroHeadline from "@/components/site/home/HeroHeadline";
import HeroScreenTabs from "@/components/site/home/HeroScreenTabs";
import HeroScreenWindow from "@/components/site/home/HeroScreenWindow";
import BlurIn from "@/components/site/motion/BlurIn";
import GridBackground from "@/components/site/section/GridBackground";
import GridBeams from "@/components/site/section/GridBeams";
import SiteLinkButton from "@/components/site/section/SiteLinkButton";
import { Tabs } from "@/components/ui/tabs";
import { BRAND_DESCRIPTION, brandManifest } from "@/constants/brand/brandManifest";
import { CLIENT_PORTAL_DASHBOARD_PATH } from "@/constants/routes/clientPortalRoutes";
import { WORKSPACE_DASHBOARD_PATH } from "@/constants/routes/workspaceRoutes";
import { HERO_BEAMS } from "@/constants/site/heroBeams";
import { SITE_SCREEN_ORDER } from "@/constants/site/siteScreens";
import type { SiteScreenId } from "@/types/site/site";

/** Grid lines in the accent, shown only in a soft circle around the pointer (position set on pointer move). */
const ACCENT_LINE = "color-mix(in oklab, var(--chart-1) 45%, transparent)";
const POINTER_MASK = "radial-gradient(220px circle at var(--hero-x, -999px) var(--hero-y, -999px), black, transparent)";

function isScreenId(value: string): value is SiteScreenId {
  return (SITE_SCREEN_ORDER as string[]).includes(value);
}

/**
 * Centered hero: a badge, the tagline with an accent word, both portals, then tabs that switch the
 * workspace window. A warm light falls from the top-left, coral beams run along the grid lines, and the
 * grid lights up around the pointer.
 */
export default function Hero() {
  const sectionRef = useRef<HTMLElement>(null);
  const [screen, setScreen] = useState<SiteScreenId>(SITE_SCREEN_ORDER[0]);

  // Writes CSS variables straight to the section so following the pointer never re-renders React.
  const trackPointer = (event: PointerEvent<HTMLElement>) => {
    const section = sectionRef.current;
    if (!section) return;
    const rect = section.getBoundingClientRect();
    section.style.setProperty("--hero-x", `${event.clientX - rect.left}px`);
    section.style.setProperty("--hero-y", `${event.clientY - rect.top}px`);
  };

  return (
    <section
      ref={sectionRef}
      onPointerMove={trackPointer}
      className="group/hero relative overflow-hidden border-b border-border bg-background pt-14 lg:pt-20"
    >
      <div aria-hidden="true" className="hero-shine pointer-events-none absolute inset-0" />
      <GridBackground cellSize={HERO_BEAMS.cellSize} />
      <GridBeams config={HERO_BEAMS} />
      <GridBackground
        cellSize={HERO_BEAMS.cellSize}
        lineColor={ACCENT_LINE}
        mask={POINTER_MASK}
        className="opacity-0 transition-opacity duration-500 group-hover/hero:opacity-100"
      />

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
