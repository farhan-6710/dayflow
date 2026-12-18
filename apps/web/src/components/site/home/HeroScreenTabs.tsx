import { m } from "framer-motion";

import { TabsList, TabsTrigger } from "@/components/ui/tabs";
import { SITE_SCREEN_ORDER, SITE_SCREENS } from "@/constants/site/siteScreens";
import type { SiteScreenId } from "@/types/site/site";

const PILL_SPRING = { type: "spring", stiffness: 420, damping: 34 } as const;

/** One tab per workspace page; the raised pill slides to the selected one. */
export default function HeroScreenTabs({ active }: { active: SiteScreenId }) {
  return (
    <TabsList
      aria-label="Workspace pages"
      className="h-auto max-w-full flex-wrap gap-1 rounded-2xl border border-border bg-card/80 p-1.5 backdrop-blur-sm sm:rounded-full"
    >
      {SITE_SCREEN_ORDER.map((id) => (
        <TabsTrigger
          key={id}
          value={id}
          className="isolate flex-none rounded-full px-4 py-2 text-sm font-normal text-muted-foreground transition-colors data-[state=active]:bg-transparent data-[state=active]:text-foreground dark:data-[state=active]:border-transparent dark:data-[state=active]:bg-transparent"
        >
          {active === id && (
            <m.span
              layoutId="hero-screen-pill"
              transition={PILL_SPRING}
              aria-hidden="true"
              className="absolute inset-0 -z-10 rounded-full border border-border bg-background shadow-sm"
            />
          )}
          {SITE_SCREENS[id].label}
        </TabsTrigger>
      ))}
    </TabsList>
  );
}
