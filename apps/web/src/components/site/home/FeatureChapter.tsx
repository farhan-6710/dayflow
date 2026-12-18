import { m } from "framer-motion";
import { ArrowRight } from "lucide-react";

import FeatureSatellite from "@/components/site/faux/FeatureSatellite";
import ScreenFrame from "@/components/site/section/ScreenFrame";
import SiteLinkButton from "@/components/site/section/SiteLinkButton";
import { WORKSPACE_DASHBOARD_PATH } from "@/constants/routes/workspaceRoutes";
import { CHAPTER_EASE } from "@/constants/site/siteMotion";
import { SITE_SCREEN_SIZE, SITE_SCREENS } from "@/constants/site/siteScreens";
import { useThemeMode } from "@/hooks/layout/useThemeMode";
import type { FeatureChapterItem } from "@/types/site/site";

type FeatureChapterProps = {
  feature: FeatureChapterItem;
  index: number;
};

/** Rises in once its top reaches 88% of the screen (GSAP "top 88%" in the original). */
const CHAPTER_VIEWPORT = { once: true, margin: "0px 0px -12% 0px" };

/** One vertical chapter on the features rail: a workspace screenshot that eases in as it passes, then the copy. */
export default function FeatureChapter({ feature, index }: FeatureChapterProps) {
  const number = String(index + 1).padStart(2, "0");
  const { isDark } = useThemeMode();
  const screen = SITE_SCREENS[feature.screen];

  return (
    <article data-index={index} className="flex min-h-[min(78vh,44rem)] flex-col justify-center gap-7 py-12 lg:py-16">
      <m.div
        initial={{ opacity: 0, y: 56 }}
        whileInView={{ opacity: 1, y: 0 }}
        viewport={CHAPTER_VIEWPORT}
        transition={{ duration: 0.9, ease: CHAPTER_EASE }}
        className="relative"
      >
        <ScreenFrame className="shadow-lg">
          <img
            src={isDark ? screen.dark : screen.light}
            alt={screen.alt}
            width={SITE_SCREEN_SIZE.width}
            height={SITE_SCREEN_SIZE.height}
            loading="lazy"
            decoding="async"
            draggable={false}
            className="absolute inset-0 size-full object-cover object-top select-none"
          />
        </ScreenFrame>
        <FeatureSatellite slug={feature.slug} />
      </m.div>

      <m.div
        initial={{ opacity: 0, y: 40 }}
        whileInView={{ opacity: 1, y: 0 }}
        viewport={CHAPTER_VIEWPORT}
        transition={{ duration: 0.8, delay: 0.08, ease: CHAPTER_EASE }}
        className="min-w-0 max-w-xl"
      >
        <p className="m-0 font-serif text-lg text-muted-foreground italic">Feature {number}</p>
        <h3 className="mt-3 mb-0 font-heading text-2xl leading-tight text-foreground sm:text-3xl">{feature.title}</h3>
        <p className="mt-4 mb-0 text-muted-foreground">{feature.summary}</p>
        <ul className="mt-5 mb-0 grid list-none gap-2.5 p-0">
          {feature.benefits.map((benefit) => (
            <li key={benefit} className="flex items-start gap-2.5 text-sm text-foreground">
              <span aria-hidden="true" className="mt-2 size-1.5 shrink-0 rounded-full bg-chart-1" />
              {benefit}
            </li>
          ))}
        </ul>
        <SiteLinkButton to={WORKSPACE_DASHBOARD_PATH} className="mt-7 h-auto min-h-9 max-w-full self-start py-2 text-left whitespace-normal">
          Try {feature.title.toLowerCase()}
          <ArrowRight className="size-4" aria-hidden="true" />
        </SiteLinkButton>
      </m.div>
    </article>
  );
}
