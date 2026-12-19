import {
  WORKSPACE_DASHBOARD_PATH,
  WORKSPACE_PROJECTS_MANAGEMENT_PATH,
  WORKSPACE_SETTINGS_PATH,
  WORKSPACE_TASKS_CALENDAR_PATH,
} from "@/constants/routes/workspaceRoutes";
import AccountView from "@/components/account/AccountView";

// Workspace account page
export default function AccountPage() {
  return (
    <AccountView
      roleLabel="Workspace owner"
      homePath={WORKSPACE_DASHBOARD_PATH}
      tasksPath={WORKSPACE_TASKS_CALENDAR_PATH}
      projectsPath={WORKSPACE_PROJECTS_MANAGEMENT_PATH}
      settingsPath={WORKSPACE_SETTINGS_PATH}
      showStats
    />
  );
}
