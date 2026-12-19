import {
  CLIENT_PORTAL_ANALYTICS_PATH,
  CLIENT_PORTAL_DASHBOARD_PATH,
  CLIENT_PORTAL_PROJECTS_PATH,
  CLIENT_PORTAL_SETTINGS_PATH,
} from "@/constants/routes/clientPortalRoutes";
import AccountView from "@/components/account/AccountView";

// Client portal account page
export default function ClientAccountPage() {
  return (
    <AccountView
      roleLabel="Client portal"
      homePath={CLIENT_PORTAL_DASHBOARD_PATH}
      projectsPath={CLIENT_PORTAL_PROJECTS_PATH}
      analyticsPath={CLIENT_PORTAL_ANALYTICS_PATH}
      settingsPath={CLIENT_PORTAL_SETTINGS_PATH}
      showStats={false}
    />
  );
}
