import { useState, type FormEvent } from "react";
import { useMutation } from "@tanstack/react-query";
import { useNavigate } from "react-router";

import AuthFormAlert from "@/components/auth/AuthFormAlert";
import PasswordField from "@/components/shared/PasswordField";
import SubmitButton from "@/components/shared/SubmitButton";
import { MIN_PASSWORD_LENGTH } from "@/constants/auth/auth";
import { useAuth } from "@/hooks/auth/useAuth";
import { updatePassword } from "@/services/account/accountService";
import { showToast } from "@/utils/shared/showToast";

export default function ResetPasswordForm({ homePath }: { homePath: string }) {
  const { clearPasswordRecovery } = useAuth();
  const navigate = useNavigate();

  const [password, setPassword] = useState("");
  const [confirm, setConfirm] = useState("");
  const [error, setError] = useState<string | null>(null);

  // Save the new password, then open the app
  const saveMutation = useMutation({
    mutationFn: () => updatePassword(password),
    onSuccess: () => {
      clearPasswordRecovery();
      showToast("success", "Password updated.");
      void navigate(homePath, { replace: true });
    },
    onError: (saveError) => setError(saveError.message),
  });

  // Check the passwords, then save
  const onSubmit = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    setError(null);
    if (password.length < MIN_PASSWORD_LENGTH) {
      setError(`Use at least ${MIN_PASSWORD_LENGTH} characters for your password.`);
      return;
    }
    if (password !== confirm) {
      setError("Those passwords don't match.");
      return;
    }
    saveMutation.mutate();
  };

  return (
    <form onSubmit={onSubmit} className="space-y-4">
      <PasswordField
        id="reset-password"
        label="New password"
        autoComplete="new-password"
        hint={`At least ${MIN_PASSWORD_LENGTH} characters.`}
        value={password}
        onChange={setPassword}
        disabled={saveMutation.isPending}
      />
      <PasswordField
        id="reset-password-confirm"
        label="Confirm password"
        autoComplete="new-password"
        value={confirm}
        onChange={setConfirm}
        disabled={saveMutation.isPending}
      />
      {error && <AuthFormAlert message={error} variant="error" />}
      <SubmitButton loading={saveMutation.isPending} className="w-full">
        Update password
      </SubmitButton>
    </form>
  );
}
