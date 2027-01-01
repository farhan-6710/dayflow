import { WORKSPACE_AUTH_PATH, WORKSPACE_SETTINGS_PATH } from "@/constants/routes/workspaceRoutes";
import SettingsView from "@/components/settings/SettingsView";

/** Preferences, appearance, the assistant's API key, email, and password — profile lives on Account. */
export default function SettingsPage() {
  return <SettingsView settingsPath={WORKSPACE_SETTINGS_PATH} authPath={WORKSPACE_AUTH_PATH} hasAssistant />;
}
