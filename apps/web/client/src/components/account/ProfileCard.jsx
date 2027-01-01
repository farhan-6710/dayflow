import { useState } from "react";
import { useMutation } from "@tanstack/react-query";
import { UserRound } from "lucide-react";

import SettingsCard from "@/components/settings/SettingsCard";
import SubmitButton from "@/components/shared/SubmitButton";
import TextField from "@/components/shared/TextField";
import UserAvatar from "@/components/shared/UserAvatar";
import { BRAND_NAME } from "@/constants/brand/brandManifest";
import { useAuth } from "@/hooks/auth/useAuth";
import { useSignedInUser } from "@/hooks/auth/useSignedInUser";
import { useWarnBeforeLeaving } from "@/hooks/unsaved-changes/useWarnBeforeLeaving";
import { updateProfile } from "@/services/account/profilesService";
import { isDemoAccount } from "@/utils/auth/isDemoAccount";
import { getInitials } from "@/utils/auth/userNameAndPicture";
import { showToast } from "@/utils/shared/showToast";

// The form to change the name and picture
export default function ProfileCard() {
  const { user, profile, refreshUser } = useAuth();
  const { displayName, avatarUrl } = useSignedInUser();

  // The form starts from the saved profile
  const savedForm = {
    name: profile?.display_name ?? "",
    avatar: profile?.avatar_url ?? "",
  };
  const [form, setForm] = useState(savedForm);
  const hasUnsavedChanges = form.name !== savedForm.name || form.avatar !== savedForm.avatar;

  // The avatar and name above the fields follow what is typed
  const shownName = form.name.trim() || displayName;

  // Save the profile, then load the user again
  const saveMutation = useMutation({
    mutationFn: async () => {
      await updateProfile({ display_name: form.name.trim() || null, avatar_url: form.avatar.trim() || null });
      await refreshUser();
    },
    onSuccess: () => showToast("success", "Profile saved."),
    onError: (error) => showToast("error", error.message),
  });

  useWarnBeforeLeaving({
    id: "settings-profile",
    hasUnsavedChanges,
    onSave: saveMutation.mutateAsync,
  });

  const onSubmit = (event) => {
    event.preventDefault();
    saveMutation.mutate();
  };

  return (
    <SettingsCard
      title="Profile"
      description={`How your name and picture appear across ${BRAND_NAME}.`}
      icon={UserRound}
      isDemoAccount={isDemoAccount(user)}
    >
      <form onSubmit={onSubmit} className="space-y-4">
        <div className="flex items-center gap-3">
          <UserAvatar
            src={form.avatar.trim() || avatarUrl}
            initials={getInitials(shownName)}
            alt=""
            className="size-14 text-base"
          />
          <p className="min-w-0 truncate text-lg">{shownName}</p>
        </div>
        <TextField
          id="settings-display-name"
          label="Display name"
          autoComplete="name"
          value={form.name}
          onChange={(name) => setForm({ ...form, name })}
          disabled={saveMutation.isPending}
          required
        />
        <TextField
          id="settings-avatar-url"
          label="Avatar URL (optional)"
          type="url"
          placeholder="https://example.com/avatar.png"
          value={form.avatar}
          onChange={(avatar) => setForm({ ...form, avatar })}
          disabled={saveMutation.isPending}
        />
        <SubmitButton loading={saveMutation.isPending} disabled={!hasUnsavedChanges}>
          Save profile
        </SubmitButton>
      </form>
    </SettingsCard>
  );
}
