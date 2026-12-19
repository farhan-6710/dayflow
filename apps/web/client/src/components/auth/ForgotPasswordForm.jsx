import { useState } from "react";
import { useMutation } from "@tanstack/react-query";
import { Link, useLocation } from "react-router";

import AuthFormAlert from "@/components/auth/AuthFormAlert";
import SubmitButton from "@/components/shared/SubmitButton";
import TextField from "@/components/shared/TextField";
import { AUTH_FORM_TYPES } from "@/constants/auth/auth";
import { saveCodeVerifier } from "@/lib/session";
import { requestPasswordReset } from "@/services/account/accountService";
import { buildAuthUrl } from "@/utils/auth/authUrlParams";

// Asks for the email and sends a link to choose a new password
export default function ForgotPasswordForm({ authPath }) {
  const [email, setEmail] = useState("");

  // Set when an old reset link sent the user here
  const { state } = useLocation();
  const linkExpired = state?.linkExpired === true;

  // Email a link to choose a new password
  const resetMutation = useMutation({
    mutationFn: () =>
      requestPasswordReset({
        email,
        redirect_to: `${window.location.origin}${buildAuthUrl(authPath, AUTH_FORM_TYPES.resetPassword)}`,
      }),
    onSuccess: ({ code_verifier }) => saveCodeVerifier(code_verifier),
  });

  const onSubmit = (event) => {
    event.preventDefault();
    resetMutation.mutate();
  };

  return (
    <div className="space-y-4">
      {linkExpired && !resetMutation.isSuccess && (
        <AuthFormAlert
          variant="info"
          message="That reset link has expired or was already used. Request a new one below."
        />
      )}
      <form onSubmit={onSubmit} className="space-y-4">
        <TextField
          id="forgot-password-email"
          label="Email"
          type="email"
          autoComplete="email"
          placeholder="you@company.com"
          value={email}
          onChange={setEmail}
          disabled={resetMutation.isPending}
          required
        />
        {resetMutation.isError && <AuthFormAlert message={resetMutation.error.message} variant="error" />}
        {resetMutation.isSuccess && (
          <AuthFormAlert
            message="If an account exists for that email, we sent a reset link. Check your inbox."
            variant="success"
          />
        )}
        <SubmitButton loading={resetMutation.isPending} className="w-full">
          Send reset link
        </SubmitButton>
      </form>
      <p className="text-center text-sm text-muted-foreground">
        Remembered it?{" "}
        <Link
          to={buildAuthUrl(authPath, AUTH_FORM_TYPES.login)}
          className="text-foreground underline underline-offset-4"
        >
          Sign in
        </Link>
      </p>
    </div>
  );
}
