import { useState } from "react";

import OpeningAnimation from "@/components/layout/OpeningAnimation";
import PageContent from "@/components/layout/PageContent";
import PageTransition from "@/components/layout/PageTransition";
import AppHeader from "@/components/layout/AppHeader";
import MobileSidebar from "@/components/layout/MobileSidebar";
import Sidebar from "@/components/layout/Sidebar";
import { PageWaves } from "@/components/shared/BackgroundArt";
import { TooltipProvider } from "@/components/ui/tooltip";
import { BreadcrumbTrailContext } from "@/hooks/layout/usePageBreadcrumbs";
import { useSidebarCollapsed } from "@/hooks/layout/useSidebarCollapsed";
import UnsavedChangesProvider from "@/providers/UnsavedChangesProvider";

// The frame both portals share: sidebar, header and the page
export default function SidebarLayout({
  sidebarConfig,
  signOutRedirect,
  headerActions,
  mobileNavDescription,
}) {
  const { collapsed, toggle } = useSidebarCollapsed();
  const [isMobileNavOpen, setIsMobileNavOpen] = useState(false);
  const [trail, setTrail] = useState([]);

  return (
    // Signed-in pages only: the opener plays once, when the first one opens, never on the auth screens.
    <OpeningAnimation>
      <UnsavedChangesProvider>
        <BreadcrumbTrailContext.Provider value={{ trail, setTrail }}>
          <TooltipProvider delayDuration={200}>
            <a
              href="#main-content"
              className="sr-only rounded-lg bg-primary px-4 py-2 text-primary-foreground focus:not-sr-only focus:fixed focus:top-3 focus:left-3 focus:z-50"
            >
              Skip to content
            </a>
            <div className="fixed inset-0 flex min-w-0 overflow-hidden bg-background text-foreground">
              <PageWaves />
              <Sidebar
                config={sidebarConfig}
                collapsed={collapsed}
                onToggleSidebar={toggle}
              />
              <div className="flex min-w-0 flex-1 flex-col overflow-hidden">
                {/* As wide as the page below. Above it, so the search list is never covered */}
                <div className="relative z-10 mx-auto w-full max-w-[88rem] shrink-0 px-3 pt-3 lg:px-4 lg:pt-4">
                  <AppHeader
                    sidebarConfig={sidebarConfig}
                    signOutRedirect={signOutRedirect}
                    headerActions={headerActions}
                    onOpenMobileNav={() => setIsMobileNavOpen(true)}
                  />
                </div>
                <PageContent sidebarConfig={sidebarConfig} />
              </div>
            </div>
            <MobileSidebar
              config={sidebarConfig}
              open={isMobileNavOpen}
              onOpenChange={setIsMobileNavOpen}
              description={mobileNavDescription}
            />
            <PageTransition />
          </TooltipProvider>
        </BreadcrumbTrailContext.Provider>
      </UnsavedChangesProvider>
    </OpeningAnimation>
  );
}
