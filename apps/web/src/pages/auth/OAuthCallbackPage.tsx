import { useOAuthCallback } from "@/hooks/auth/useOAuthCallback";
import CenteredLoading from "@/components/shared/CenteredLoading";

export default function OAuthCallbackPage() {
  useOAuthCallback();
  return <CenteredLoading />;
}
