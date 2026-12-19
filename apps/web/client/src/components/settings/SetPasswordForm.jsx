import { useState } from "react";
import { useMutation } from "@tanstack/react-query";

import PasswordField from "@/components/shared/PasswordField";
import SubmitButton from "@/components/shared/SubmitButton";
import { MIN_PASSWORD_LENGTH } from "@/constants/auth/auth";
import { useAuth } from "@/hooks/auth/useAuth";
import { useRegisterUnsavedChanges } from "@/hooks/unsaved-changes/useRegisterUnsavedChanges";
import { updatePassword } from "@/services/account/accountService";
import { showToast } from "@/utils/shared/showToast";

// Adds a password to an account that only used Google so far
export default function SetPasswordForm() {
  const { refreshUser } = useAuth();
  const [password, setPassword] = useState("");
  const [confirm, setConfirm] = useState("");

  // Check the passwords. Set the password, then empty the form and load the user again
  const saveMutation = useMutation({
    mutationFn: async () => {
      if (password.length < MIN_PASSWORD_LENGTH) {
        throw new Error(`Use at least ${MIN_PASSWORD_LENGTH} characters for your password.`);
      }
      if (password !== confirm) {
        throw new Error("Those passwords don't match.");
      }

      await updatePassword({ password });
      setPassword("");
      setConfirm("");
      await refreshUser();
    },
    onSuccess: () => showToast("success", "Password set. You can now sign in with your email too."),
    onError: (error) => showToast("error", error.message),
  });

  useRegisterUnsavedChanges({
    id: "settings-password",
    isDirty: password !== "" || confirm !== "",
    onSave: saveMutation.mutateAsync,
  });

  const onSubmit = (event) => {
    event.preventDefault();
    saveMutation.mutate();
  };

  return (
    <form onSubmit={onSubmit} className="space-y-4">
      <PasswordField
        id="settings-new-password"
        label="New password"
        autoComplete="new-password"
        hint={`At least ${MIN_PASSWORD_LENGTH} characters.`}
        value={password}
        onChange={setPassword}
        disabled={saveMutation.isPending}
      />
      <PasswordField
        id="settings-confirm-password"
        label="Confirm password"
        autoComplete="new-password"
        value={confirm}
        onChange={setConfirm}
        disabled={saveMutation.isPending}
      />
      <SubmitButton variant="outline" loading={saveMutation.isPending} disabled={!password || !confirm}>
        Set password
      </SubmitButton>
    </form>
  );
}
