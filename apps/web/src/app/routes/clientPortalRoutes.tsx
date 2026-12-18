import { lazy } from "react";
import { Navigate, type RouteObject } from "react-router";

import ClientProtectedRoute from "@/components/auth/ClientProtectedRoute";
import ClientPublicRoute from "@/components/auth/ClientPublicRoute";
import ClientAppLayout from "@/components/layout/ClientAppLayout";
import LoadingBoundary from "@/components/layout/LoadingBoundary";
import { CLIENT_PORTAL_DASHBOARD_PATH, CLIENT_PORTAL_PREFIX } from "@/constants/routes/clientPortalRoutes";
import RouteErrorPage from "@/pages/RouteErrorPage";

// Each page loads on its first visit
const ClientAuthPage = lazy(() => import("@/pages/auth/ClientAuthPage"));
const NotAClientPage = lazy(() => import("@/pages/auth/NotAClientPage"));
const ClientDashboardPage = lazy(() => import("@/pages/client/ClientDashboardPage"));
const ClientProjectsPage = lazy(() => import("@/pages/client/ClientProjectsPage"));
const ClientProjectDetailPage = lazy(() => import("@/pages/client/ClientProjectDetailPage"));
const ClientNotificationsPage = lazy(() => import("@/pages/client/ClientNotificationsPage"));
const ClientAnalyticsPage = lazy(() => import("@/pages/client/ClientAnalyticsPage"));
const ClientAccountPage = lazy(() => import("@/pages/client/ClientAccountPage"));
const ClientSettingsPage = lazy(() => import("@/pages/client/ClientSettingsPage"));

// The client portal under /client-portal: sign-in, then every page inside ClientAppLayout
export const clientPortalRoute: RouteObject = {
  path: CLIENT_PORTAL_PREFIX,
  errorElement: <RouteErrorPage />,
  children: [
    {
      element: <ClientPublicRoute />,
      children: [{ element: <LoadingBoundary />, children: [{ path: "auth", element: <ClientAuthPage /> }] }],
    },
    { element: <LoadingBoundary />, children: [{ path: "not-a-client", element: <NotAClientPage /> }] },
    {
      element: <ClientProtectedRoute />,
      children: [
        {
          element: <ClientAppLayout />,
          children: [
            { index: true, element: <Navigate to="dashboard" replace /> },
            { path: "dashboard", element: <ClientDashboardPage /> },
            { path: "projects", element: <ClientProjectsPage /> },
            { path: "projects/:id", element: <ClientProjectDetailPage /> },
            { path: "notifications", element: <ClientNotificationsPage /> },
            { path: "analytics", element: <ClientAnalyticsPage /> },
            { path: "account", element: <ClientAccountPage /> },
            { path: "settings", element: <ClientSettingsPage /> },
            { path: "*", element: <Navigate to={CLIENT_PORTAL_DASHBOARD_PATH} replace /> },
          ],
        },
      ],
    },
  ],
};
