import { Navigate, type RouteObject } from "react-router";

import { LegacyProjectRedirect } from "@/app/components/LegacyProjectRedirect";
import {
  WORKSPACE_CLIENTS_MANAGEMENT_PATH,
  WORKSPACE_DAILY_REMINDERS_PATH,
  WORKSPACE_DASHBOARD_PATH,
  WORKSPACE_PREFIX,
  WORKSPACE_PROJECTS_MANAGEMENT_PATH,
  WORKSPACE_TASKS_CALENDAR_PATH,
} from "@/app/constants/workspaceRoutes";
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

function redirect(path: string, to: string): RouteObject {
  return { path, element: <Navigate to={to} replace /> };
}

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
            // Old paths, kept so existing bookmarks still land on the right page.
            redirect("projects", WORKSPACE_PROJECTS_MANAGEMENT_PATH),
            { path: "projects/:id", element: <LegacyProjectRedirect /> },
            redirect("clients", WORKSPACE_CLIENTS_MANAGEMENT_PATH),
            redirect("tasks", WORKSPACE_TASKS_CALENDAR_PATH),
            redirect("calendar", WORKSPACE_TASKS_CALENDAR_PATH),
            redirect("reminders", WORKSPACE_DAILY_REMINDERS_PATH),
            redirect("*", WORKSPACE_DASHBOARD_PATH),
          ],
        },
      ],
    },
  ],
};
