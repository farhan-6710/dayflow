import { useState } from "react";
import { useMutation } from "@tanstack/react-query";

import AuthFormAlert from "@/components/auth/AuthFormAlert";
import AuthOAuthSignIn from "@/components/auth/AuthOAuthSignIn";
import PasswordField from "@/components/shared/PasswordField";
import SubmitButton from "@/components/shared/SubmitButton";
import TextField from "@/components/shared/TextField";
import { MIN_PASSWORD_LENGTH } from "@/constants/auth/auth";
import { saveCodeVerifier, saveSession } from "@/lib/session";
import { signup } from "@/services/auth/authService";

export default function SignupForm({ homePath }) {
  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState(null);

  // Check the form, then create the account. Without an email to confirm, the route guard opens the app
  const signUpMutation = useMutation({
    mutationFn: () => {
      if (!name.trim()) {
        throw new Error("Enter your name.");
      }
      if (password.length < MIN_PASSWORD_LENGTH) {
        throw new Error(`Use at least ${MIN_PASSWORD_LENGTH} characters for your password.`);
      }

      return signup({
        full_name: name.trim(),
        email: email.trim(),
        password,
        redirect_to: `${window.location.origin}${homePath}`,
      });
    },
    onSuccess: ({ session, code_verifier }) => {
      if (session) {
        saveSession(session);
      } else {
        saveCodeVerifier(code_verifier);
      }
    },
    onError: (signUpError) => setError(signUpError.message),
  });

  const onSubmit = (event) => {
    event.preventDefault();
    setError(null);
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
        {signUpMutation.data?.session === null && (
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
