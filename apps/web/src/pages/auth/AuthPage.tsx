import AuthScreen from "@/components/auth/AuthScreen";
import { BRAND_NAME } from "@/constants/brand/brandManifest";
import { WORKSPACE_AUTH_PATH, WORKSPACE_DASHBOARD_PATH } from "@/constants/routes/workspaceRoutes";
import type { AuthPortalConfig } from "@/types/auth/authPortalConfig";

const config: AuthPortalConfig = {
  portal: "workspace",
  authPath: WORKSPACE_AUTH_PATH,
  homePath: WORKSPACE_DASHBOARD_PATH,
  illustration: "illo-auth-workspace",
  showDemoLogin: true,
  signInDescription: "Use your email and password to open your workspace.",
  signUpDescription: "Add your name, email and a password to get started.",
  resetDescription: `Enter a new password for your ${BRAND_NAME} account.`,
};

export default function AuthPage() {
  return <AuthScreen config={config} />;
}
