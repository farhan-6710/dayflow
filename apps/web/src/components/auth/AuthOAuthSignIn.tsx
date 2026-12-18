import { useState } from "react";
import { Loader2 } from "lucide-react";

import GoogleIcon from "@/components/auth/GoogleIcon";
import { Button } from "@/components/ui/button";
import { signInWithOAuthProvider } from "@/services/auth/oauthService";
import { formatAuthErrorMessage } from "@/utils/auth/formatAuthErrorMessage";
import { isDesktopApp } from "@/utils/shared/platform";
import { showToast } from "@/utils/shared/showToast";

type AuthOAuthSignInProps = {
  disabled?: boolean;
  redirectPath: string;
  onError: (message: string) => void;
  onBeforeSignIn: () => void;
};

export default function AuthOAuthSignIn({ disabled = false, redirectPath, onError, onBeforeSignIn }: AuthOAuthSignInProps) {
  const [loading, setLoading] = useState(false);

  const handleClick = async () => {
    onBeforeSignIn();
    setLoading(true);
    if (isDesktopApp()) {
      showToast("info", "Opening your browser to sign in with Google…");
    }
    const result = await signInWithOAuthProvider("google", redirectPath);
    setLoading(false);

    if (result.ok) {
      return;
    }
    if (result.popupBlocked) {
      showToast("error", "Your browser blocked the sign-in popup. Allow popups for this site and try again.");
    } else if (result.cancelled) {
      showToast("info", "Google sign-in was cancelled.");
    } else {
      onError(formatAuthErrorMessage(result.message ?? "Google sign-in failed. Please try again."));
    }
  };

  return (
    <>
      <div className="flex items-center gap-3 text-xs text-muted-foreground">
        <span className="h-px flex-1 bg-border" />
        or
        <span className="h-px flex-1 bg-border" />
      </div>
      <Button
        type="button"
        variant="outline"
        size="lg"
        className="w-full"
        disabled={disabled || loading}
        onClick={() => void handleClick()}
      >
        {loading ? <Loader2 className="animate-spin" aria-hidden="true" /> : <GoogleIcon />}
        Continue with Google
      </Button>
    </>
  );
}
