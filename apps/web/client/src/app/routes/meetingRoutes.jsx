import { lazy } from "react";

import ProtectedRoute from "@/components/auth/ProtectedRoute";
import LoadingBoundary from "@/components/layout/LoadingBoundary";
import { CLIENT_PORTAL_AUTH_PATH } from "@/constants/routes/clientPortalRoutes";
import { MEETING_PREFIX } from "@/constants/routes/meetingRoutes";
import RouteErrorPage from "@/pages/RouteErrorPage";

// The page loads on its first visit
const MeetingPage = lazy(() => import("@/pages/meetings/MeetingPage"));

// The video call of a meeting, outside both portals. A shared link is mostly opened by a client, so that is
// the sign-in page it leads to. It accepts every account
export const meetingRoute = {
  path: MEETING_PREFIX,
  element: <ProtectedRoute authPath={CLIENT_PORTAL_AUTH_PATH} />,
  errorElement: <RouteErrorPage />,
  children: [{ element: <LoadingBoundary />, children: [{ path: ":id", element: <MeetingPage /> }] }],
};
