import { useState, type FormEvent } from "react";
import { useMutation } from "@tanstack/react-query";

import PasswordField from "@/components/shared/PasswordField";
import SubmitButton from "@/components/shared/SubmitButton";
import { MIN_PASSWORD_LENGTH } from "@/constants/auth/auth";
import { useAuth } from "@/hooks/auth/useAuth";
import { useRegisterUnsavedChanges } from "@/hooks/unsaved-changes/useRegisterUnsavedChanges";
import { updatePassword } from "@/services/account/accountService";
import { showToast } from "@/utils/shared/showToast";

export default function SetPasswordForm() {
  const { refreshUser } = useAuth();
  const [password, setPassword] = useState("");
  const [confirm, setConfirm] = useState("");

  // Set the password, then empty the form and load the user again
  const saveMutation = useMutation({
    mutationFn: async () => {
      await updatePassword(password);
      setPassword("");
      setConfirm("");
      await refreshUser();
    },
    onSuccess: () => showToast("success", "Password set. You can now sign in with your email too."),
    onError: (error) => showToast("error", error.message),
  });

  // Check the passwords, then save. Throws on failure, so the unsaved changes question stays open
  const save = async () => {
    if (password.length < MIN_PASSWORD_LENGTH) {
      showToast("error", `Use at least ${MIN_PASSWORD_LENGTH} characters for your password.`);
      throw new Error("The password is too short.");
    }
    if (password !== confirm) {
      showToast("error", "Those passwords don't match.");
      throw new Error("The passwords do not match.");
    }
    await saveMutation.mutateAsync();
  };

  useRegisterUnsavedChanges({
    id: "settings-password",
    isDirty: password !== "" || confirm !== "",
    onSave: save,
  });

  // The user has already seen the error as a toast
  const onSubmit = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    save().catch(() => undefined);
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
