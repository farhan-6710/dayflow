import { Menu } from "lucide-react";

import Breadcrumbs from "@/components/layout/Breadcrumbs";
import PortalUserHeaderMenu from "@/components/layout/PortalUserHeaderMenu";
import ShellNavSearch from "@/components/layout/ShellNavSearch";
import Reveal from "@/components/shared/Reveal";
import ThemeToggle from "@/components/shared/ThemeToggle";
import { Button } from "@/components/ui/button";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";

// The top bar: breadcrumbs, search, theme and account menu
export default function ShellHeader({
  sidebarConfig,
  signOutRedirect,
  headerActions,
  onOpenMobileNav,
}) {
  return (
    <Reveal as="header" kind="shell-down" className={cn(panelClassName, "flex h-16 items-center gap-1 px-2 sm:gap-2 sm:px-3 md:gap-3 md:px-5")}>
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

      <ShellNavSearch nav={sidebarConfig.nav} placeholder={sidebarConfig.searchPlaceholder} />

      <div className="flex shrink-0 items-center gap-1 sm:gap-2">
        <ThemeToggle />
        {headerActions}
        <PortalUserHeaderMenu
          accountPath={sidebarConfig.profilePath}
          settingsPath={sidebarConfig.settingsPath}
          signOutRedirect={signOutRedirect}
        />
      </div>
    </Reveal>
  );
}
