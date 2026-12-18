import { createBrowserRouter } from "react-router";

import WorkspacePathRedirect from "@/components/layout/WorkspacePathRedirect";
import { clientPortalRoute } from "@/app/routes/clientPortalRoutes";
import { meetingRoute } from "@/app/routes/meetingRoutes";
import { oauthRoute } from "@/app/routes/oauthRoutes";
import { siteRoute } from "@/app/routes/siteRoutes";
import { workspaceRoute } from "@/app/routes/workspaceRoutes";
import { queryClient } from "@/lib/queryClient";

/** Every route in the app. Each portal's tree lives in `app/routes/`. */
export const router = createBrowserRouter([
  siteRoute,
  oauthRoute,
  workspaceRoute,
  clientPortalRoute,
  meetingRoute,
  { path: "*", element: <WorkspacePathRedirect /> },
]);

// Opening a page always loads its data again and shows the skeleton, never the data of an earlier visit.
// Queries of the app shell, marked `keepOnNavigate`, stay
let openPath = window.location.pathname;
router.subscribe(({ location }) => {
  if (location.pathname === openPath) return;
  openPath = location.pathname;
  queryClient.removeQueries({ predicate: (query) => !query.meta?.keepOnNavigate });
});
