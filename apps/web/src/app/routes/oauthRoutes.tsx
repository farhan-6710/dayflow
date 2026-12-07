import type { RouteObject } from "react-router";

import { DESKTOP_OAUTH_BRIDGE_PATH, OAUTH_CALLBACK_PATH } from "@/app/constants/oauthRoutes";
import { lazyRoutePage } from "@/app/lazyRoute";
import { CenteredLoading } from "@/shared/components/CenteredLoading";
import { RouteErrorPage } from "@/shared/pages/RouteErrorPage";

const OAuthCallbackPage = lazyRoutePage(
  () => import("@/shared/auth/pages/OAuthCallbackPage"),
  "OAuthCallbackPage",
  <CenteredLoading />,
);
const DesktopOAuthBridgePage = lazyRoutePage(
  () => import("@/shared/auth/pages/DesktopOAuthBridgePage"),
  "DesktopOAuthBridgePage",
  <CenteredLoading />,
);

/** Google sign-in return pages: the web popup callback and the browser-to-desktop bridge. */
export const oauthRoutes: RouteObject[] = [
  { path: OAUTH_CALLBACK_PATH, element: <OAuthCallbackPage />, errorElement: <RouteErrorPage /> },
  { path: DESKTOP_OAUTH_BRIDGE_PATH, element: <DesktopOAuthBridgePage />, errorElement: <RouteErrorPage /> },
];
