import AppShellLayout from "@/components/layout/AppShellLayout";
import { BRAND_NAME, brandManifest } from "@/constants/brand/brandManifest";
import {
  CLIENT_PORTAL_ACCOUNT_PATH,
  CLIENT_PORTAL_ANALYTICS_PATH,
  CLIENT_PORTAL_AUTH_PATH,
  CLIENT_PORTAL_DASHBOARD_PATH,
  CLIENT_PORTAL_NOTIFICATIONS_PATH,
  CLIENT_PORTAL_PROJECTS_PATH,
  CLIENT_PORTAL_SETTINGS_PATH,
} from "@/constants/routes/clientPortalRoutes";
import type { ShellSidebarConfig } from "@/types/layout/shell";

const sidebarConfig: ShellSidebarConfig = {
  homeLink: CLIENT_PORTAL_DASHBOARD_PATH,
  brandSubtitle: brandManifest.portals.client.subtitle,
  nav: [
    { label: "Dashboard", to: CLIENT_PORTAL_DASHBOARD_PATH, icon: "dashboard" },
    { label: "Projects", to: CLIENT_PORTAL_PROJECTS_PATH, icon: "projects" },
    { label: "Notifications", to: CLIENT_PORTAL_NOTIFICATIONS_PATH, icon: "notifications" },
    { label: "Analytics", to: CLIENT_PORTAL_ANALYTICS_PATH, icon: "analytics" },
    { label: "Account", to: CLIENT_PORTAL_ACCOUNT_PATH, icon: "account" },
    { label: "Settings", to: CLIENT_PORTAL_SETTINGS_PATH, icon: "settings" },
  ],
  searchPlaceholder: "Search pages...",
  profilePath: CLIENT_PORTAL_ACCOUNT_PATH,
  settingsPath: CLIENT_PORTAL_SETTINGS_PATH,
  quickAction: {
    image: "illo-sidebar-client",
    title: "Projects",
    description: "Updates and activities from your provider.",
    buttonLabel: "View Projects",
    buttonTo: CLIENT_PORTAL_PROJECTS_PATH,
  },
};

export default function ClientAppLayout() {
  return (
    <AppShellLayout
      sidebarConfig={sidebarConfig}
      signOutRedirect={CLIENT_PORTAL_AUTH_PATH}
      mobileNavDescription={`${BRAND_NAME} client portal navigation`}
    />
  );
}
