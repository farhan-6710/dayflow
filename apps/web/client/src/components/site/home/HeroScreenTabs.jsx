import SlidingTabIndicator from "@/components/shared/SlidingTabIndicator";
import { TabsList, TabsTrigger } from "@/components/ui/tabs";
import { SITE_SCREEN_ORDER, SITE_SCREENS } from "@/constants/site/siteScreens";

/** One tab per workspace page; the raised pill slides to the selected one. */
export default function HeroScreenTabs({ active }) {
  return (
    <TabsList
      aria-label="Workspace pages"
      className="h-auto max-w-full flex-wrap gap-1 rounded-2xl border border-border bg-card/80 p-1.5 backdrop-blur-sm sm:rounded-full"
    >
      {SITE_SCREEN_ORDER.map((id) => (
        // The focused tab is always the selected one, so its pill shows the focus
        <TabsTrigger
          key={id}
          value={id}
          className="group/tab isolate flex-none rounded-full px-4 py-2 text-sm font-normal text-muted-foreground transition-colors duration-250 focus-visible:border-transparent focus-visible:ring-0 focus-visible:outline-none data-[state=active]:bg-transparent data-[state=active]:text-foreground dark:data-[state=active]:border-transparent dark:data-[state=active]:bg-transparent"
        >
          {active === id && (
            <SlidingTabIndicator
              id="hero-screen"
              radius={999}
              className="border border-border bg-background shadow-sm transition-colors group-focus-visible/tab:border-foreground/25"
            />
          )}
          {SITE_SCREENS[id].label}
        </TabsTrigger>
      ))}
    </TabsList>
  );
}
