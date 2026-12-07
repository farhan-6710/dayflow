import { Navigate, type RouteObject } from "react-router";

import { WORKSPACE_DASHBOARD_PATH, WORKSPACE_PREFIX } from "@/app/constants/workspaceRoutes";
import {
  AccountPage,
  AnalyticsPage,
  AuthPage,
  ClientDetailPage,
  ClientsManagementPage,
  DashboardPage,
  NotificationsPage,
  ProjectDetailPage,
  ProjectNotePage,
  ProjectsManagementPage,
  RemindersManagementPage,
  SettingsPage,
  TasksCalendarPage,
} from "@/app/routes/workspacePages";
import { ProtectedRoute } from "@/features/workspace/auth/components/ProtectedRoute";
import { PublicRoute } from "@/features/workspace/auth/components/PublicRoute";
import { AppLayout } from "@/features/workspace/layouts/AppLayout";
import { RouteErrorPage } from "@/shared/pages/RouteErrorPage";

/** The owner's workspace under `/workspace`: sign-in, then every page inside `AppLayout`. */
export const workspaceRoute: RouteObject = {
  path: WORKSPACE_PREFIX,
  errorElement: <RouteErrorPage />,
  children: [
    { element: <PublicRoute />, children: [{ path: "auth", element: <AuthPage /> }] },
    {
      element: <ProtectedRoute />,
      children: [
        {
          element: <AppLayout />,
          children: [
            { index: true, element: <Navigate to="dashboard" replace /> },
            { path: "dashboard", element: <DashboardPage /> },
            { path: "tasks-calendar", element: <TasksCalendarPage /> },
            { path: "projects-management", element: <ProjectsManagementPage /> },
            { path: "projects-management/:id", element: <ProjectDetailPage /> },
            { path: "projects-management/:id/notes/:noteId", element: <ProjectNotePage /> },
            { path: "clients-management", element: <ClientsManagementPage /> },
            { path: "clients-management/:id", element: <ClientDetailPage /> },
            { path: "daily-reminders", element: <RemindersManagementPage /> },
            { path: "notifications", element: <NotificationsPage /> },
            { path: "analytics", element: <AnalyticsPage /> },
            { path: "account", element: <AccountPage /> },
            { path: "settings", element: <SettingsPage /> },
            { path: "*", element: <Navigate to={WORKSPACE_DASHBOARD_PATH} replace /> },
          ],
        },
      ],
    },
  ],
};
