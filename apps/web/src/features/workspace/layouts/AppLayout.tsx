import {
  WORKSPACE_ACCOUNT_PATH,
  WORKSPACE_ANALYTICS_PATH,
  WORKSPACE_AUTH_PATH,
  WORKSPACE_CLIENTS_MANAGEMENT_PATH,
  WORKSPACE_DAILY_REMINDERS_PATH,
  WORKSPACE_DASHBOARD_PATH,
  WORKSPACE_NOTIFICATIONS_PATH,
  WORKSPACE_PROJECTS_MANAGEMENT_PATH,
  WORKSPACE_SETTINGS_PATH,
  WORKSPACE_TASKS_CALENDAR_PATH,
} from "@/app/constants/workspaceRoutes";
import { AssistantLauncher } from "@/features/workspace/assistant/components/AssistantLauncher";
import { useReminderAlerts } from "@/features/workspace/reminders/hooks/useReminderAlerts";
import { NotificationsHeaderButton } from "@/features/workspace/notifications/components/NotificationsHeaderButton";
import { BRAND_NAME, brandManifest } from "@/shared/brand/brandManifest";
import { AppShellLayout } from "@/shared/layouts/AppShellLayout";
import type { ShellSidebarConfig } from "@/shared/types/components";

const sidebarConfig: ShellSidebarConfig = {
  homeLink: WORKSPACE_DASHBOARD_PATH,
  brandSubtitle: brandManifest.portals.workspace.subtitle,
  nav: [
    { label: "Dashboard", to: WORKSPACE_DASHBOARD_PATH, icon: "dashboard" },
    { label: "Tasks Calendar", to: WORKSPACE_TASKS_CALENDAR_PATH, icon: "tasks" },
    { label: "Projects Management", to: WORKSPACE_PROJECTS_MANAGEMENT_PATH, icon: "projects" },
    { label: "Clients Management", to: WORKSPACE_CLIENTS_MANAGEMENT_PATH, icon: "clients" },
    { label: "Daily Reminders", to: WORKSPACE_DAILY_REMINDERS_PATH, icon: "reminders" },
    { label: "Notifications", to: WORKSPACE_NOTIFICATIONS_PATH, icon: "notifications" },
    { label: "Analytics", to: WORKSPACE_ANALYTICS_PATH, icon: "analytics" },
    { label: "Account", to: WORKSPACE_ACCOUNT_PATH, icon: "account" },
    { label: "Settings", to: WORKSPACE_SETTINGS_PATH, icon: "settings" },
  ],
  searchPlaceholder: "Search pages...",
  profilePath: WORKSPACE_ACCOUNT_PATH,
  settingsPath: WORKSPACE_SETTINGS_PATH,
  quickAction: {
    image: "illo-sidebar-workspace",
    title: "Today",
    description: "Keep the day on track from the calendar.",
    buttonLabel: "Tasks Calendar",
    buttonTo: WORKSPACE_TASKS_CALENDAR_PATH,
  },
};

export function AppLayout() {
  useReminderAlerts();

  return (
    <>
      <AppShellLayout
        sidebarConfig={sidebarConfig}
        signOutRedirect={WORKSPACE_AUTH_PATH}
        headerActions={<NotificationsHeaderButton />}
        mobileNavDescription={`${BRAND_NAME} workspace navigation`}
      />
      <AssistantLauncher />
    </>
  );
}
