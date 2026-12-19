import { useOAuthCallback } from "@/hooks/auth/useOAuthCallback";
import CenteredLoading from "@/components/shared/CenteredLoading";

// Google returns here after sign-in. Only shows a spinner
export default function OAuthCallbackPage() {
  useOAuthCallback();
  return <CenteredLoading />;
}
