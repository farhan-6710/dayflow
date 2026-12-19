import { useState } from "react";
import { useMutation } from "@tanstack/react-query";
import { useNavigate } from "react-router";

import AuthFormAlert from "@/components/auth/AuthFormAlert";
import PasswordField from "@/components/shared/PasswordField";
import SubmitButton from "@/components/shared/SubmitButton";
import { MIN_PASSWORD_LENGTH } from "@/constants/auth/auth";
import { useAuth } from "@/hooks/auth/useAuth";
import { updatePassword } from "@/services/account/accountService";
import { showToast } from "@/utils/shared/showToast";

// The form to choose a new password, opened from the link in the email
export default function ResetPasswordForm({ homePath }) {
  const { clearPasswordRecovery } = useAuth();
  const navigate = useNavigate();

  const [password, setPassword] = useState("");
  const [confirm, setConfirm] = useState("");

  // Check the passwords. Save the new one, then open the app
  const saveMutation = useMutation({
    mutationFn: () => {
      if (password.length < MIN_PASSWORD_LENGTH) {
        throw new Error(`Use at least ${MIN_PASSWORD_LENGTH} characters for your password.`);
      }
      if (password !== confirm) {
        throw new Error("Those passwords don't match.");
      }

      return updatePassword({ password });
    },
    onSuccess: () => {
      clearPasswordRecovery();
      showToast("success", "Password updated.");
      navigate(homePath, { replace: true });
    },
  });

  const onSubmit = (event) => {
    event.preventDefault();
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
      {saveMutation.isError && <AuthFormAlert message={saveMutation.error.message} variant="error" />}
      <SubmitButton loading={saveMutation.isPending} className="w-full">
        Update password
      </SubmitButton>
    </form>
  );
}
