import { useMutation } from "@tanstack/react-query";
import { ArrowRight, Loader2 } from "lucide-react";

import AuthFormAlert from "@/components/auth/AuthFormAlert";
import { Button } from "@/components/ui/button";
import { DEMO_ACCOUNT } from "@/constants/auth/demoAccount";
import { signInWithEmail } from "@/services/auth/authService";
import { formatAuthErrorMessage } from "@/utils/auth/formatAuthErrorMessage";

// The green one-click way into the shared demo workspace
export default function DemoLoginButton({ label }: { label: string }) {
  // Sign in. The route guard then opens the app, so there is nothing to do on success
  const signInMutation = useMutation({
    mutationFn: () => signInWithEmail(DEMO_ACCOUNT.email, DEMO_ACCOUNT.password),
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
        <AuthFormAlert message={formatAuthErrorMessage(signInMutation.error.message)} variant="error" />
      )}
    </div>
  );
}
