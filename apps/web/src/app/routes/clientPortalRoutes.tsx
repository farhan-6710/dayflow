import { Navigate, type RouteObject } from "react-router";

import { CLIENT_PORTAL_DASHBOARD_PATH, CLIENT_PORTAL_PREFIX } from "@/app/constants/clientPortalRoutes";
import { lazyRoutePage } from "@/app/lazyRoute";
import { ClientProtectedRoute } from "@/features/client/auth/components/ClientProtectedRoute";
import { ClientPublicRoute } from "@/features/client/auth/components/ClientPublicRoute";
import { ClientAppLayout } from "@/features/client/layouts/ClientAppLayout";
import { CenteredLoading } from "@/shared/components/CenteredLoading";
import { RouteErrorPage } from "@/shared/pages/RouteErrorPage";

const ClientAuthPage = lazyRoutePage(
  () => import("@/features/client/auth/pages/ClientAuthPage"),
  "ClientAuthPage",
  <CenteredLoading />,
);
const NotAClientPage = lazyRoutePage(
  () => import("@/features/client/auth/pages/NotAClientPage"),
  "NotAClientPage",
  <CenteredLoading />,
);
const DashboardPage = lazyRoutePage(() => import("@/features/client/pages/ClientDashboardPage"), "ClientDashboardPage");
const ProjectsPage = lazyRoutePage(() => import("@/features/client/pages/ClientProjectsPage"), "ClientProjectsPage");
const ProjectDetailPage = lazyRoutePage(
  () => import("@/features/client/pages/ClientProjectDetailPage"),
  "ClientProjectDetailPage",
);
const NotificationsPage = lazyRoutePage(
  () => import("@/features/client/pages/ClientNotificationsPage"),
  "ClientNotificationsPage",
);
const AnalyticsPage = lazyRoutePage(() => import("@/features/client/pages/ClientAnalyticsPage"), "ClientAnalyticsPage");
const AccountPage = lazyRoutePage(() => import("@/features/client/pages/ClientAccountPage"), "ClientAccountPage");
const SettingsPage = lazyRoutePage(() => import("@/features/client/pages/ClientSettingsPage"), "ClientSettingsPage");

/** The client portal under `/client-portal`: sign-in, the not-a-client page, then every page inside `ClientAppLayout`. */
export const clientPortalRoute: RouteObject = {
  path: CLIENT_PORTAL_PREFIX,
  errorElement: <RouteErrorPage />,
  children: [
    { element: <ClientPublicRoute />, children: [{ path: "auth", element: <ClientAuthPage /> }] },
    { path: "not-a-client", element: <NotAClientPage /> },
    {
      element: <ClientProtectedRoute />,
      children: [
        {
          element: <ClientAppLayout />,
          children: [
            { index: true, element: <Navigate to="dashboard" replace /> },
            { path: "dashboard", element: <DashboardPage /> },
            { path: "projects", element: <ProjectsPage /> },
            { path: "projects/:id", element: <ProjectDetailPage /> },
            { path: "notifications", element: <NotificationsPage /> },
            { path: "analytics", element: <AnalyticsPage /> },
            { path: "account", element: <AccountPage /> },
            { path: "settings", element: <SettingsPage /> },
            { path: "*", element: <Navigate to={CLIENT_PORTAL_DASHBOARD_PATH} replace /> },
          ],
        },
      ],
    },
  ],
};
