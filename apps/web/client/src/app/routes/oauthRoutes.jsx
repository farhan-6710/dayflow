import { lazy } from "react";

import PageLoadingSpinner from "@/components/layout/PageLoadingSpinner";
import { DESKTOP_OAUTH_BRIDGE_PATH, OAUTH_CALLBACK_PATH } from "@/constants/routes/oauthRoutes";
import RouteErrorPage from "@/pages/RouteErrorPage";

// Each page loads on its first visit
const OAuthCallbackPage = lazy(() => import("@/pages/auth/OAuthCallbackPage"));
const DesktopOAuthBridgePage = lazy(() => import("@/pages/auth/DesktopOAuthBridgePage"));

// Where Google sign-in returns to: the web popup, and the browser-to-desktop bridge
export const oauthRoute = {
  element: <PageLoadingSpinner />,
  errorElement: <RouteErrorPage />,
  children: [
    { path: OAUTH_CALLBACK_PATH, element: <OAuthCallbackPage /> },
    { path: DESKTOP_OAUTH_BRIDGE_PATH, element: <DesktopOAuthBridgePage /> },
  ],
};
