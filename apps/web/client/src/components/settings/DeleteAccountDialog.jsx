import { useState } from "react";
import { useMutation } from "@tanstack/react-query";
import { useNavigate } from "react-router";

import AuthFormAlert from "@/components/auth/AuthFormAlert";
import FormDialog from "@/components/shared/FormDialog";
import PasswordField from "@/components/shared/PasswordField";
import TextField from "@/components/shared/TextField";
import { useAuth } from "@/hooks/auth/useAuth";
import { clearSession } from "@/lib/session";
import { deleteAccount } from "@/services/account/accountService";
import { isSameEmail } from "@/utils/auth/isSameEmail";
import { showToast } from "@/utils/shared/showToast";

// Says what is deleted, and asks for the password. A Google account has none, so it asks for the email
export default function DeleteAccountDialog({ authPath, onClose }) {
  const { user } = useAuth();
  const navigate = useNavigate();
  const [password, setPassword] = useState("");
  const [typedEmail, setTypedEmail] = useState("");

  // Check the email, delete the account, then sign out on this device and open the sign-in page
  const deleteMutation = useMutation({
    mutationFn: async () => {
      if (!user.has_password && !isSameEmail(typedEmail, user.email)) {
        throw new Error("That is not the email of this account.");
      }

      await deleteAccount(user.has_password ? { password } : {});
      clearSession();
    },
    onSuccess: () => {
      showToast("success", "Your account is deleted.");
      navigate(authPath, { replace: true });
    },
  });

  const onSubmit = (event) => {
    event.preventDefault();
    deleteMutation.mutate();
  };

  return (
    <FormDialog
      title="Delete your account?"
      description="Your login and everything in your workspace are deleted for good: clients, projects, notes, tasks, todos, reminders, and the meetings and chats with your clients. What you added to a freelancer's project stays with them. This can't be undone."
      submitLabel="Delete my account"
      submitVariant="destructive"
      saving={deleteMutation.isPending}
      onClose={() => !deleteMutation.isPending && onClose()}
      onSubmit={onSubmit}
    >
      {user.has_password ? (
        <PasswordField
          id="delete-account-password"
          label="Your password"
          autoComplete="current-password"
          value={password}
          onChange={setPassword}
          disabled={deleteMutation.isPending}
        />
      ) : (
        <TextField
          id="delete-account-email"
          label="Your email"
          hint={`Type ${user.email} to confirm.`}
          type="email"
          autoComplete="off"
          value={typedEmail}
          onChange={setTypedEmail}
          disabled={deleteMutation.isPending}
          required
        />
      )}
      {deleteMutation.isError && <AuthFormAlert message={deleteMutation.error.message} variant="error" />}
    </FormDialog>
  );
}
