import { useMutation } from "@tanstack/react-query";
import { ArrowRight, Loader2 } from "lucide-react";

import AuthFormAlert from "@/components/auth/AuthFormAlert";
import { Button } from "@/components/ui/button";
import { DEMO_ACCOUNT } from "@/constants/auth/demoAccount";
import { saveSession } from "@/lib/session";
import { login } from "@/services/auth/authService";

// The green one-click way into the shared demo workspace
export default function DemoLoginButton({ label }) {
  // Sign in and save the session. The route guard then opens the app
  const signInMutation = useMutation({
    mutationFn: () => login(DEMO_ACCOUNT),
    onSuccess: saveSession,
  });

  return (
    <div className="grid gap-2">
      <Button
        type="button"
        size="lg"
        className="w-full bg-success text-success-foreground hover:bg-success/90"
        disabled={signInMutation.isPending}
        onClick={() => signInMutation.mutate()}
      >
        {signInMutation.isPending && <Loader2 className="animate-spin" aria-hidden="true" />}
        {label}
        {!signInMutation.isPending && <ArrowRight aria-hidden="true" />}
      </Button>
      {signInMutation.isError && (
        <AuthFormAlert message={signInMutation.error.message} variant="error" />
      )}
    </div>
  );
}
