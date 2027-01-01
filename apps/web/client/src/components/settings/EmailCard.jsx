import { useState } from "react";
import { useMutation } from "@tanstack/react-query";
import { AnimatePresence } from "framer-motion";
import { Mail } from "lucide-react";

import SettingsCard from "@/components/settings/SettingsCard";
import ConfirmationModal from "@/components/shared/ConfirmationModal";
import SubmitButton from "@/components/shared/SubmitButton";
import TextField from "@/components/shared/TextField";
import { useAuth } from "@/hooks/auth/useAuth";
import { useWarnBeforeLeaving } from "@/hooks/unsaved-changes/useWarnBeforeLeaving";
import { saveCodeVerifier } from "@/lib/session";
import { updateEmail } from "@/services/account/accountService";
import { isDemoAccount } from "@/utils/auth/isDemoAccount";
import { showToast } from "@/utils/shared/showToast";

// settingsPath: this portal's settings page, where the confirmation link opens
export default function EmailCard({ settingsPath }) {
  const { user, refreshUser } = useAuth();
  const currentEmail = user?.email ?? "";

  const [newEmail, setNewEmail] = useState("");
  const [confirmOpen, setConfirmOpen] = useState(false);

  const nextEmail = newEmail.trim().toLowerCase();
  const isChanged = nextEmail !== "" && nextEmail !== currentEmail.toLowerCase();

  // Ask for the change, then empty the form. The email only changes after both links are confirmed
  const saveMutation = useMutation({
    mutationFn: async () => {
      const { code_verifier } = await updateEmail({
        email: nextEmail,
        redirect_to: `${window.location.origin}${settingsPath}?email-change=pending`,
      });
      saveCodeVerifier(code_verifier);
      setConfirmOpen(false);
      setNewEmail("");
      await refreshUser();
    },
    onSuccess: () => showToast("success", "Verification links sent. Check both inboxes."),
    onError: (error) =>
      showToast("error", error.message || "Couldn't start the email change. Please try again."),
  });

  useWarnBeforeLeaving({
    id: "settings-email",
    hasUnsavedChanges: isChanged,
    onSave: saveMutation.mutateAsync,
  });

  // Ask before sending the links
  const onSubmit = (event) => {
    event.preventDefault();
    if (isChanged) setConfirmOpen(true);
  };

  return (
    <SettingsCard title="Email" description="The address you sign in with." icon={Mail} isDemoAccount={isDemoAccount(user)}>
      <form onSubmit={onSubmit} className="space-y-4">
        <TextField
          id="settings-current-email"
          label="Current email"
          type="email"
          value={currentEmail}
          disabled
          readOnly
        />
        <TextField
          id="settings-new-email"
          label="New email"
          type="email"
          autoComplete="email"
          placeholder="new@example.com"
          value={newEmail}
          onChange={setNewEmail}
          disabled={saveMutation.isPending}
          required
        />
        {user?.new_email && (
          <p role="status" className="rounded-lg border border-border bg-muted/40 px-3 py-2 text-sm text-pretty">
            Change to {user.new_email} is pending. Confirm the links in both inboxes to finish it.
          </p>
        )}
        <SubmitButton variant="outline" loading={saveMutation.isPending} disabled={!isChanged}>
          Change email
        </SubmitButton>
      </form>
      <AnimatePresence>
        {confirmOpen && (
          <ConfirmationModal
            key="dialog"
            title="Change your email?"
            description={`We'll send verification links to ${currentEmail} and ${nextEmail}. Your login email changes only after you confirm both. Until then, keep signing in with your current address.`}
            confirmLabel="Send verification links"
            confirmVariant="default"
            loading={saveMutation.isPending}
            onConfirm={() => saveMutation.mutate()}
            onClose={() => setConfirmOpen(false)}
          />
        )}
      </AnimatePresence>
    </SettingsCard>
  );
}
