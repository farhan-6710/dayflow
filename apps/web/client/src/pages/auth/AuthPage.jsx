import AuthScreen from "@/components/auth/AuthScreen";
import { BRAND_NAME } from "@/constants/brand/brandManifest";
import { WORKSPACE_AUTH_PATH, WORKSPACE_DASHBOARD_PATH } from "@/constants/routes/workspaceRoutes";

const config = {
  portal: "workspace",
  authPath: WORKSPACE_AUTH_PATH,
  homePath: WORKSPACE_DASHBOARD_PATH,
  illustration: "illo-auth-workspace",
  signInDescription: "Use your email and password to open your workspace.",
  signUpDescription: "Add your name, email and a password to get started.",
  demoDescription: "No account needed. It opens a shared workspace with sample data.",
  resetDescription: `Enter a new password for your ${BRAND_NAME} account.`,
};

// Workspace sign-in page
export default function AuthPage() {
  return <AuthScreen config={config} />;
}
