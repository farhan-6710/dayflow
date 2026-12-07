import { createBrowserRouter } from "react-router";

import { LegacyPathRedirect } from "@/app/components/LegacyPathRedirect";
import { LEGACY_ADMIN_PORTAL_PREFIX } from "@/app/constants/legacyRoutes";
import { clientPortalRoute } from "@/app/routes/clientPortalRoutes";
import { oauthRoutes } from "@/app/routes/oauthRoutes";
import { siteRoute } from "@/app/routes/siteRoutes";
import { workspaceRoute } from "@/app/routes/workspaceRoutes";

/** Every route in the app. Each portal's tree lives in `app/routes/`. */
export const router = createBrowserRouter([
  siteRoute,
  { path: `${LEGACY_ADMIN_PORTAL_PREFIX}/*`, element: <LegacyPathRedirect /> },
  ...oauthRoutes,
  workspaceRoute,
  clientPortalRoute,
  { path: "*", element: <LegacyPathRedirect /> },
]);
