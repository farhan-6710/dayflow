import HeroFloatingCards from "@/components/site/previews/HeroFloatingCards";
import ScreenFrame from "@/components/site/section/ScreenFrame";
import { TabsContent } from "@/components/ui/tabs";
import { SITE_SCREEN_ORDER, SITE_SCREEN_SIZE, SITE_SCREENS } from "@/constants/site/siteScreens";
import { useThemeMode } from "@/hooks/layout/useThemeMode";

/**
 * The workspace window under the hero: the selected page in the active theme, fading out at the bottom.
 * Every capture stays mounted so switching tabs crossfades instead of reloading.
 */
export default function HeroScreenWindow() {
  const { isDark } = useThemeMode();

  return (
    <div className="relative mx-auto w-full max-w-6xl">
      <ScreenFrame>
        {SITE_SCREEN_ORDER.map((id, index) => {
          const screen = SITE_SCREENS[id];
          return (
            <TabsContent
              key={id}
              value={id}
              forceMount
              className="absolute inset-0 transition-[opacity,transform] duration-400 data-[state=inactive]:pointer-events-none data-[state=inactive]:scale-[0.99] data-[state=inactive]:opacity-0"
            >
              <img
                src={isDark ? screen.dark : screen.light}
                alt={screen.alt}
                width={SITE_SCREEN_SIZE.width}
                height={SITE_SCREEN_SIZE.height}
                fetchPriority={index === 0 ? "high" : "low"}
                decoding="async"
                draggable={false}
                className="size-full object-cover object-top select-none"
              />
            </TabsContent>
          );
        })}
      </ScreenFrame>
      {/* The window runs into the next section instead of ending on a hard edge. */}
      <div aria-hidden="true" className="pointer-events-none absolute inset-x-0 bottom-0 h-1/4 bg-gradient-to-t from-background to-transparent" />
      <HeroFloatingCards />
    </div>
  );
}
