import { Suspense, useEffect, useRef } from "react";
import { Outlet, useLocation } from "react-router";

import Breadcrumbs from "@/components/layout/Breadcrumbs";

/** Scrollable main area. The key remounts each route, so it plays its entrance and starts at the top. */
export default function PageContent({ sidebarConfig }) {
  const { pathname } = useLocation();
  const mainRef = useRef(null);

  // Start every page at the top
  useEffect(() => {
    mainRef.current?.scrollTo(0, 0);
  }, [pathname]);

  return (
    <main
      id="main-content"
      ref={mainRef}
      tabIndex={-1}
      className="relative min-h-0 flex-1 overflow-x-hidden overflow-y-auto overscroll-y-contain outline-none"
    >
      <Suspense fallback={null}>
        <div key={pathname} className="mx-auto w-full max-w-[88rem] px-3 pt-3 pb-6 lg:px-4 lg:pt-4">
          {/* No room in the header on phones, so the trail sits above the page. */}
          <Breadcrumbs nav={sidebarConfig.nav} homeLink={sidebarConfig.homeLink} className="mb-3 md:hidden" />
          <Outlet />
        </div>
      </Suspense>
    </main>
  );
}
