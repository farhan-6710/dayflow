import { createBrowserRouter } from "react-router";

import { WorkspacePathRedirect } from "@/app/components/WorkspacePathRedirect";
import { clientPortalRoute } from "@/app/routes/clientPortalRoutes";
import { oauthRoutes } from "@/app/routes/oauthRoutes";
import { siteRoute } from "@/app/routes/siteRoutes";
import { workspaceRoute } from "@/app/routes/workspaceRoutes";

/** Every route in the app. Each portal's tree lives in `app/routes/`. */
export const router = createBrowserRouter([
  siteRoute,
  ...oauthRoutes,
  workspaceRoute,
  clientPortalRoute,
  { path: "*", element: <WorkspacePathRedirect /> },
]);
