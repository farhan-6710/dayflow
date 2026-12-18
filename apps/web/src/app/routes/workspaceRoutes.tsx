import { lazy } from "react";
import { Navigate, type RouteObject } from "react-router";

import ProtectedRoute from "@/components/auth/ProtectedRoute";
import PublicRoute from "@/components/auth/PublicRoute";
import AppLayout from "@/components/layout/AppLayout";
import LoadingBoundary from "@/components/layout/LoadingBoundary";
import { WORKSPACE_DASHBOARD_PATH, WORKSPACE_PREFIX } from "@/constants/routes/workspaceRoutes";
import RouteErrorPage from "@/pages/RouteErrorPage";

// Each page loads on its first visit
const AuthPage = lazy(() => import("@/pages/auth/AuthPage"));
const DashboardPage = lazy(() => import("@/pages/workspace/DashboardPage"));
const TasksCalendarPage = lazy(() => import("@/pages/workspace/TasksCalendarPage"));
const ProjectsManagementPage = lazy(() => import("@/pages/workspace/ProjectsManagementPage"));
const ProjectDetailPage = lazy(() => import("@/pages/workspace/ProjectDetailPage"));
const ProjectNotePage = lazy(() => import("@/pages/workspace/ProjectNotePage"));
const ClientsManagementPage = lazy(() => import("@/pages/workspace/ClientsManagementPage"));
const ClientDetailPage = lazy(() => import("@/pages/workspace/ClientDetailPage"));
const RemindersManagementPage = lazy(() => import("@/pages/workspace/RemindersManagementPage"));
const NotificationsPage = lazy(() => import("@/pages/workspace/NotificationsPage"));
const AnalyticsPage = lazy(() => import("@/pages/workspace/AnalyticsPage"));
const AccountPage = lazy(() => import("@/pages/workspace/AccountPage"));
const SettingsPage = lazy(() => import("@/pages/workspace/SettingsPage"));

// The freelancer workspace under /workspace: sign-in, then every page inside AppLayout
export const workspaceRoute: RouteObject = {
  path: WORKSPACE_PREFIX,
  errorElement: <RouteErrorPage />,
  children: [
    {
      element: <PublicRoute />,
      children: [{ element: <LoadingBoundary />, children: [{ path: "auth", element: <AuthPage /> }] }],
    },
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
