import AuthScreen from "@/components/auth/AuthScreen";
import { CLIENT_PORTAL_AUTH_PATH, CLIENT_PORTAL_DASHBOARD_PATH } from "@/constants/routes/clientPortalRoutes";

const config = {
  portal: "client",
  authPath: CLIENT_PORTAL_AUTH_PATH,
  homePath: CLIENT_PORTAL_DASHBOARD_PATH,
  illustration: "illo-auth-client",
  signInDescription: "Use the email on your client profile to continue.",
  signUpDescription: "Use the same email your provider has on file for you.",
  demoDescription: "You don't need an account to try the client portal. Continue with the shared demo account, which already has a project in it.",
  resetDescription: "Enter a new password for your client account.",
};

// Client portal sign-in page
export default function ClientAuthPage() {
  return <AuthScreen config={config} />;
}
