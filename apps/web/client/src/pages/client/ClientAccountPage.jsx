import {
  CLIENT_PORTAL_DASHBOARD_PATH,
  CLIENT_PORTAL_PROJECTS_PATH,
  CLIENT_PORTAL_SETTINGS_PATH,
} from "@/constants/routes/clientPortalRoutes";
import AccountView from "@/components/account/AccountView";

export default function ClientAccountPage() {
  return (
    <AccountView
      roleLabel="Client portal"
      homePath={CLIENT_PORTAL_DASHBOARD_PATH}
      tasksPath={CLIENT_PORTAL_PROJECTS_PATH}
      projectsPath={CLIENT_PORTAL_PROJECTS_PATH}
      settingsPath={CLIENT_PORTAL_SETTINGS_PATH}
      showStats={false}
    />
  );
}
