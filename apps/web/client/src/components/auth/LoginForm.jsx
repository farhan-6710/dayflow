import { useState } from "react";
import { useMutation } from "@tanstack/react-query";
import { Link } from "react-router";

import AuthFormAlert from "@/components/auth/AuthFormAlert";
import AuthOAuthSignIn from "@/components/auth/AuthOAuthSignIn";
import DemoLoginButton from "@/components/auth/DemoLoginButton";
import PasswordField from "@/components/shared/PasswordField";
import SubmitButton from "@/components/shared/SubmitButton";
import TextField from "@/components/shared/TextField";
import { AUTH_FORM_TYPES } from "@/constants/auth/auth";
import { saveSession } from "@/lib/session";
import { login } from "@/services/auth/authService";
import { buildAuthUrl } from "@/utils/auth/authUrlParams";

// The sign-in form with email and password
export default function LoginForm({ authPath, homePath, demoDescription }) {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState(null);

  // Sign in and save the session. The route guard then opens the app
  const signInMutation = useMutation({
    mutationFn: () => login({ email: email.trim(), password }),
    onSuccess: saveSession,
    onError: (signInError) => setError(signInError.message),
  });

  const onSubmit = (event) => {
    event.preventDefault();
    setError(null);
    signInMutation.mutate();
  };

  return (
    <div className="space-y-4">
      <form onSubmit={onSubmit} className="space-y-4">
        <TextField
          id="login-email"
          label="Email"
          type="email"
          autoComplete="email"
          placeholder="you@company.com"
          value={email}
          onChange={setEmail}
          disabled={signInMutation.isPending}
          required
        />
        <div className="space-y-1.5">
          <PasswordField
            id="login-password"
            label="Password"
            autoComplete="current-password"
            value={password}
            onChange={setPassword}
            disabled={signInMutation.isPending}
          />
          <Link
            to={buildAuthUrl(authPath, AUTH_FORM_TYPES.forgotPassword)}
            className="inline-block py-1 text-sm text-muted-foreground underline underline-offset-4 hover:text-foreground"
          >
            Forgot password?
          </Link>
        </div>
        {error && <AuthFormAlert message={error} variant="error" />}
        <SubmitButton loading={signInMutation.isPending} className="w-full">
          Sign in
        </SubmitButton>
      </form>

      <AuthOAuthSignIn
        disabled={signInMutation.isPending}
        redirectPath={homePath}
        onError={setError}
        onBeforeSignIn={() => setError(null)}
      />
      <div className="space-y-2">
        <DemoLoginButton label="Continue with demo account" />
        <p className="text-center text-xs text-muted-foreground text-pretty">{demoDescription}</p>
      </div>
    </div>
  );
}
