import { useState, type FormEvent } from "react";
import { useMutation } from "@tanstack/react-query";

import AuthFormAlert from "@/components/auth/AuthFormAlert";
import AuthOAuthSignIn from "@/components/auth/AuthOAuthSignIn";
import PasswordField from "@/components/shared/PasswordField";
import SubmitButton from "@/components/shared/SubmitButton";
import TextField from "@/components/shared/TextField";
import { MIN_PASSWORD_LENGTH } from "@/constants/auth/auth";
import { signUpWithEmail } from "@/services/auth/authService";
import { formatAuthErrorMessage } from "@/utils/auth/formatAuthErrorMessage";

export default function SignupForm({ homePath }: { homePath: string }) {
  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState<string | null>(null);

  // Create the account. Without an email to confirm, the route guard opens the app
  const signUpMutation = useMutation({
    mutationFn: () => signUpWithEmail(email.trim(), password, name.trim(), homePath),
    onError: (signUpError) => setError(formatAuthErrorMessage(signUpError.message)),
  });

  // Check the form, then create the account
  const onSubmit = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    setError(null);
    signUpMutation.reset();
    if (!name.trim()) {
      setError("Enter your name.");
      return;
    }
    if (password.length < MIN_PASSWORD_LENGTH) {
      setError(`Use at least ${MIN_PASSWORD_LENGTH} characters for your password.`);
      return;
    }
    signUpMutation.mutate();
  };

  return (
    <div className="space-y-4">
      <form onSubmit={onSubmit} className="space-y-4">
        <TextField
          id="signup-name"
          label="Name"
          autoComplete="name"
          value={name}
          onChange={setName}
          disabled={signUpMutation.isPending}
          required
        />
        <TextField
          id="signup-email"
          label="Email"
          type="email"
          autoComplete="email"
          placeholder="you@company.com"
          value={email}
          onChange={setEmail}
          disabled={signUpMutation.isPending}
          required
        />
        <PasswordField
          id="signup-password"
          label="Password"
          autoComplete="new-password"
          hint={`At least ${MIN_PASSWORD_LENGTH} characters.`}
          value={password}
          onChange={setPassword}
          disabled={signUpMutation.isPending}
        />
        {signUpMutation.data?.requiresEmailConfirmation && (
          <AuthFormAlert message="Account created. Check your inbox for the confirmation link." variant="success" />
        )}
        {error && <AuthFormAlert message={error} variant="error" />}
        <SubmitButton loading={signUpMutation.isPending} className="w-full">
          Create account
        </SubmitButton>
      </form>

      <AuthOAuthSignIn
        disabled={signUpMutation.isPending}
        redirectPath={homePath}
        onError={setError}
        onBeforeSignIn={() => setError(null)}
      />
    </div>
  );
}
