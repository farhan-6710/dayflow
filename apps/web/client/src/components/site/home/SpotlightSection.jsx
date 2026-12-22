import { SITE_FEATURES_PATH } from "@/constants/routes/siteRoutes";
import TodayAgenda from "@/components/site/previews/TodayAgenda";
import BrandSeal from "@/components/site/home/BrandSeal";
import SpotlightBadge from "@/components/site/home/SpotlightBadge";
import SpotlightStats from "@/components/site/home/SpotlightStats";
import BlurIn from "@/components/site/motion/BlurIn";
import AccentText from "@/components/site/section/AccentText";
import PageSection from "@/components/site/section/PageSection";
import SectionIntro from "@/components/site/section/SectionIntro";
import SiteLinkButton from "@/components/site/section/SiteLinkButton";
import { FLOATING_ICONS } from "@/constants/site/floatingIcons";
import { SPOTLIGHT, TAGLINE } from "@/constants/site/homeContent";

/** Eatrrite's founder spotlight layout (3fr story, 2fr quote and facts), telling why DayFlow exists. */
export default function SpotlightSection() {
  return (
    <PageSection tone="card" icons={FLOATING_ICONS.spotlight}>
      <div className="grid items-start gap-12 lg:grid-cols-[3fr_2fr] lg:gap-14">
        <div className="min-w-0">
          <SectionIntro eyebrow={SPOTLIGHT.pill} title={SPOTLIGHT.title} accent={SPOTLIGHT.accent} lead={SPOTLIGHT.lead} />
          <BlurIn delay={0.2}>
            <p className="mt-3 mb-0 max-w-xl text-muted-foreground">{SPOTLIGHT.text}</p>
          </BlurIn>
          <BlurIn delay={0.25} className="relative mt-8 mb-6 max-w-md">
            <div className="h-80 w-full">
              <TodayAgenda />
            </div>
            <BrandSeal className="absolute -top-5 -right-5 hidden size-24 sm:inline-flex" />
            <SpotlightBadge className="absolute -bottom-5 left-3 sm:left-4" />
          </BlurIn>
        </div>
        <div className="min-w-0">
          <BlurIn delay={0.12}>
            <div className="rounded-lg border border-foreground/15 bg-background p-5 sm:p-6">
              <p className="m-0 font-serif text-2xl text-foreground italic sm:text-3xl">
                “{TAGLINE.lead} <AccentText>{TAGLINE.accent}</AccentText>”
              </p>
              <p className="mt-3 mb-0 text-sm text-muted-foreground">{SPOTLIGHT.citation}</p>
            </div>
          </BlurIn>
          <BlurIn delay={0.18}>
            <SpotlightStats />
          </BlurIn>
          <BlurIn delay={0.24} className="mt-8">
            <SiteLinkButton to={SITE_FEATURES_PATH} size="xl">{SPOTLIGHT.cta}</SiteLinkButton>
          </BlurIn>
        </div>
      </div>
    </PageSection>
  );
}
