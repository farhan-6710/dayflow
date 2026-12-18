import { useMemo, useState, type ReactNode } from "react";

import AppOpener from "@/components/layout/AppOpener";
import PageOutlet from "@/components/layout/PageOutlet";
import RouteTransition from "@/components/layout/RouteTransition";
import ShellHeader from "@/components/layout/ShellHeader";
import ShellMobileNavSheet from "@/components/layout/ShellMobileNavSheet";
import ShellSidebar from "@/components/layout/ShellSidebar";
import { TooltipProvider } from "@/components/ui/tooltip";
import { BreadcrumbTrailContext } from "@/hooks/layout/usePageBreadcrumbs";
import { useSidebarCollapsed } from "@/hooks/layout/useSidebarCollapsed";
import UnsavedChangesProvider from "@/providers/UnsavedChangesProvider";
import type { BreadcrumbItem, ShellSidebarConfig } from "@/types/layout/shell";

type AppShellLayoutProps = {
  sidebarConfig: ShellSidebarConfig;
  signOutRedirect: string;
  headerActions?: ReactNode;
  mobileNavDescription: string;
};

export default function AppShellLayout({
  sidebarConfig,
  signOutRedirect,
  headerActions,
  mobileNavDescription,
}: AppShellLayoutProps) {
  const { collapsed, toggle } = useSidebarCollapsed();
  const [isMobileNavOpen, setIsMobileNavOpen] = useState(false);
  const [trail, setTrail] = useState<BreadcrumbItem[]>([]);
  const breadcrumbs = useMemo(() => ({ trail, setTrail }), [trail]);

  return (
    // Signed-in pages only: the opener plays when the shell first mounts (a refresh or a sign-in),
    // never on the auth screens.
    <AppOpener>
      <UnsavedChangesProvider>
        <BreadcrumbTrailContext.Provider value={breadcrumbs}>
          <TooltipProvider delayDuration={200}>
            <a
              href="#main-content"
              className="sr-only rounded-lg bg-primary px-4 py-2 text-primary-foreground focus:not-sr-only focus:fixed focus:top-3 focus:left-3 focus:z-50"
            >
              Skip to content
            </a>
            <div className="fixed inset-0 flex min-w-0 overflow-hidden bg-background text-foreground">
              <ShellSidebar
                config={sidebarConfig}
                collapsed={collapsed}
                onToggleSidebar={toggle}
              />
              <div className="flex min-w-0 flex-1 flex-col overflow-hidden">
                <ShellHeader
                  sidebarConfig={sidebarConfig}
                  signOutRedirect={signOutRedirect}
                  headerActions={headerActions}
                  onOpenMobileNav={() => setIsMobileNavOpen(true)}
                />
                <PageOutlet sidebarConfig={sidebarConfig} />
              </div>
            </div>
            <ShellMobileNavSheet
              config={sidebarConfig}
              open={isMobileNavOpen}
              onOpenChange={setIsMobileNavOpen}
              description={mobileNavDescription}
            />
            <RouteTransition />
          </TooltipProvider>
        </BreadcrumbTrailContext.Provider>
      </UnsavedChangesProvider>
    </AppOpener>
  );
}
