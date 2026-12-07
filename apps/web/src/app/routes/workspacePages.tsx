import { lazyRoutePage } from "@/app/lazyRoute";
import { CenteredLoading } from "@/shared/components/CenteredLoading";

/** Workspace pages, each loaded on first visit. */
export const AuthPage = lazyRoutePage(
  () => import("@/features/workspace/auth/pages/AuthPage"),
  "AuthPage",
  <CenteredLoading />,
);
export const DashboardPage = lazyRoutePage(
  () => import("@/features/workspace/dashboard/pages/DashboardPage"),
  "DashboardPage",
);
export const TasksCalendarPage = lazyRoutePage(
  () => import("@/features/workspace/tasks/pages/TasksCalendarPage"),
  "TasksCalendarPage",
);
export const ProjectsManagementPage = lazyRoutePage(
  () => import("@/features/workspace/projects/pages/ProjectsManagementPage"),
  "ProjectsManagementPage",
);
export const ProjectDetailPage = lazyRoutePage(
  () => import("@/features/workspace/projects/pages/ProjectDetailPage"),
  "ProjectDetailPage",
);
export const ProjectNotePage = lazyRoutePage(
  () => import("@/features/workspace/projects/pages/ProjectNotePage"),
  "ProjectNotePage",
);
export const ClientsManagementPage = lazyRoutePage(
  () => import("@/features/workspace/clients-management/pages/ClientsManagementPage"),
  "ClientsManagementPage",
);
export const ClientDetailPage = lazyRoutePage(
  () => import("@/features/workspace/clients-management/pages/ClientDetailPage"),
  "ClientDetailPage",
);
export const RemindersManagementPage = lazyRoutePage(
  () => import("@/features/workspace/reminders/pages/RemindersManagementPage"),
  "RemindersManagementPage",
);
export const NotificationsPage = lazyRoutePage(
  () => import("@/features/workspace/notifications/pages/NotificationsPage"),
  "NotificationsPage",
);
export const AnalyticsPage = lazyRoutePage(
  () => import("@/features/workspace/analytics/pages/AnalyticsPage"),
  "AnalyticsPage",
);
export const AccountPage = lazyRoutePage(
  () => import("@/features/workspace/account/pages/AccountPage"),
  "AccountPage",
);
export const SettingsPage = lazyRoutePage(
  () => import("@/features/workspace/settings/pages/SettingsPage"),
  "SettingsPage",
);
