import { useState, type FormEvent } from "react";
import { useMutation } from "@tanstack/react-query";
import { Link } from "react-router";

import AuthFormAlert from "@/components/auth/AuthFormAlert";
import AuthOAuthSignIn from "@/components/auth/AuthOAuthSignIn";
import DemoLoginButton from "@/components/auth/DemoLoginButton";
import PasswordField from "@/components/shared/PasswordField";
import SubmitButton from "@/components/shared/SubmitButton";
import TextField from "@/components/shared/TextField";
import { AUTH_FORM_TYPES } from "@/constants/auth/auth";
import { signInWithEmail } from "@/services/auth/authService";
import { buildAuthUrl } from "@/utils/auth/authUrlParams";
import { formatAuthErrorMessage } from "@/utils/auth/formatAuthErrorMessage";

type LoginFormProps = {
  authPath: string;
  homePath: string;
  showDemoLogin: boolean;
};

export default function LoginForm({ authPath, homePath, showDemoLogin }: LoginFormProps) {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState<string | null>(null);

  // Sign in. The route guard then opens the app, so there is nothing to do on success
  const signInMutation = useMutation({
    mutationFn: () => signInWithEmail(email.trim(), password),
    onError: (signInError) => setError(formatAuthErrorMessage(signInError.message)),
  });

  const onSubmit = (event: FormEvent<HTMLFormElement>) => {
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
      {showDemoLogin && <DemoLoginButton label="Continue with demo account" />}
    </div>
  );
}
