import { CLIENT_PORTAL_AUTH_PATH, CLIENT_PORTAL_SETTINGS_PATH } from "@/constants/routes/clientPortalRoutes";
import SettingsView from "@/components/settings/SettingsView";

// Client portal settings page
export default function ClientSettingsPage() {
  return <SettingsView settingsPath={CLIENT_PORTAL_SETTINGS_PATH} authPath={CLIENT_PORTAL_AUTH_PATH} />;
}
