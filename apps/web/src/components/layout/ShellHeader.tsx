import { Menu } from "lucide-react";
import type { ReactNode } from "react";

import Breadcrumbs from "@/components/layout/Breadcrumbs";
import PortalUserHeaderMenu from "@/components/layout/PortalUserHeaderMenu";
import ShellNavSearch from "@/components/layout/ShellNavSearch";
import Reveal from "@/components/shared/Reveal";
import ThemeToggle from "@/components/shared/ThemeToggle";
import { Button } from "@/components/ui/button";
import type { ShellSidebarConfig } from "@/types/layout/shell";

type ShellHeaderProps = {
  sidebarConfig: ShellSidebarConfig;
  signOutRedirect: string;
  headerActions?: ReactNode;
  onOpenMobileNav: () => void;
};

export default function ShellHeader({
  sidebarConfig,
  signOutRedirect,
  headerActions,
  onOpenMobileNav,
}: ShellHeaderProps) {
  return (
    <Reveal as="header" kind="shell-down" className="flex h-16 shrink-0 items-center gap-1 border-b border-border bg-sidebar px-3 sm:gap-2 md:gap-3 md:px-6 lg:px-8">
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
