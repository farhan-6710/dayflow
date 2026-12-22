import { Menu } from "lucide-react";

import Breadcrumbs from "@/components/layout/Breadcrumbs";
import HeaderAccountMenu from "@/components/layout/HeaderAccountMenu";
import HeaderSearch from "@/components/layout/HeaderSearch";
import FadeIn from "@/components/shared/FadeIn";
import ThemeToggle from "@/components/shared/ThemeToggle";
import { Button } from "@/components/ui/button";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";

// The top bar: breadcrumbs, search, theme and account menu
export default function AppHeader({
  sidebarConfig,
  signOutRedirect,
  headerActions,
  onOpenMobileNav,
}) {
  return (
    <FadeIn as="header" kind="header" className={cn(panelClassName, "flex h-16 items-center gap-1 px-2 sm:gap-2 sm:px-3 md:gap-3 md:px-5")}>
      <Button
        variant="ghost"
        size="icon-lg"
        className="lg:hidden"
        aria-label="Open navigation"
        onClick={onOpenMobileNav}
      >
        <Menu aria-hidden="true" />
      </Button>

      <Breadcrumbs nav={sidebarConfig.nav} homeLink={sidebarConfig.homeLink} className="mr-auto hidden flex-1 md:block" />

      <HeaderSearch nav={sidebarConfig.nav} placeholder={sidebarConfig.searchPlaceholder} />

      <div className="flex shrink-0 items-center gap-1 sm:gap-2">
        <ThemeToggle />
        {headerActions}
        <HeaderAccountMenu
          accountPath={sidebarConfig.profilePath}
          settingsPath={sidebarConfig.settingsPath}
          signOutRedirect={signOutRedirect}
        />
      </div>
    </FadeIn>
  );
}
