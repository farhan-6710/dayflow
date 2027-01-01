import { useMutation } from "@tanstack/react-query";
import { KeyRound } from "lucide-react";

import SetPasswordForm from "@/components/settings/SetPasswordForm";
import SettingsCard from "@/components/settings/SettingsCard";
import SubmitButton from "@/components/shared/SubmitButton";
import { AUTH_FORM_TYPES } from "@/constants/auth/auth";
import { useAuth } from "@/hooks/auth/useAuth";
import { saveCodeVerifier } from "@/lib/session";
import { requestPasswordReset } from "@/services/account/accountService";
import { buildAuthUrl } from "@/utils/auth/authUrlParams";
import { isDemoAccount } from "@/utils/auth/isDemoAccount";
import { showToast } from "@/utils/shared/showToast";

// authPath: this portal's sign-in page, where the reset link opens
export default function PasswordCard({ authPath }) {
  const { user } = useAuth();
  const email = user?.email ?? "";

  // Email a link to choose a new password
  const resetMutation = useMutation({
    mutationFn: () =>
      requestPasswordReset({
        email,
        redirect_to: `${window.location.origin}${buildAuthUrl(authPath, AUTH_FORM_TYPES.resetPassword)}`,
      }),
    onSuccess: ({ code_verifier }) => {
      saveCodeVerifier(code_verifier);
      showToast("success", `Reset link sent to ${email}.`);
    },
    onError: (error) => showToast("error", error.message),
  });

  const sendResetLink = (event) => {
    event.preventDefault();
    resetMutation.mutate();
  };

  // Google accounts have no password yet, so they can set one
  if (!user?.has_password) {
    return (
      <SettingsCard
        title="Set a password"
        description="Add a password so you can also sign in with your email, alongside Google."
        icon={KeyRound}
      >
        <SetPasswordForm />
      </SettingsCard>
    );
  }

  return (
    <SettingsCard
      title="Password"
      description={`We'll email ${email} a secure link to choose a new password. Your current one keeps working until you finish.`}
      icon={KeyRound}
      isDemoAccount={isDemoAccount(user)}
    >
      <form onSubmit={sendResetLink}>
        <SubmitButton variant="outline" loading={resetMutation.isPending} disabled={!email}>
          Send reset link
        </SubmitButton>
      </form>
    </SettingsCard>
  );
}
