import { useState, type FormEvent } from "react";
import { useMutation } from "@tanstack/react-query";

import SettingsCard from "@/components/settings/SettingsCard";
import SubmitButton from "@/components/shared/SubmitButton";
import TextField from "@/components/shared/TextField";
import UserAvatar from "@/components/shared/UserAvatar";
import { BRAND_NAME } from "@/constants/brand/brandManifest";
import { useAuth } from "@/hooks/auth/useAuth";
import { useUserDisplay } from "@/hooks/auth/useUserDisplay";
import { useRegisterUnsavedChanges } from "@/hooks/unsaved-changes/useRegisterUnsavedChanges";
import { updateAuthDisplayName } from "@/services/account/accountService";
import { updateProfile } from "@/services/account/profilesService";
import { getInitials } from "@/utils/auth/authUserDisplay";
import { showToast } from "@/utils/shared/showToast";

export default function ProfileCard() {
  const { user, profile, refreshUser } = useAuth();
  const { displayName, avatarUrl } = useUserDisplay();

  // The form starts from the saved profile
  const savedForm = {
    name: profile?.display_name ?? "",
    avatar: profile?.avatar_url ?? "",
  };
  const [form, setForm] = useState(savedForm);
  const isDirty = form.name !== savedForm.name || form.avatar !== savedForm.avatar;

  // The avatar and name above the fields follow what is typed
  const shownName = form.name.trim() || displayName;

  // Save the profile and the name on the login, then load the user again
  const saveMutation = useMutation({
    mutationFn: async () => {
      const name = form.name.trim();
      await updateProfile(user?.id ?? "", { display_name: name || null, avatar_url: form.avatar.trim() || null });
      if (name) await updateAuthDisplayName(name);
      await refreshUser();
    },
    onSuccess: () => showToast("success", "Profile saved."),
    onError: () => showToast("error", "Couldn't save your profile. Please try again."),
  });

  useRegisterUnsavedChanges({
    id: "settings-profile",
    isDirty,
    onSave: () => saveMutation.mutateAsync(),
  });

  const onSubmit = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    saveMutation.mutate();
  };

  return (
    <SettingsCard title="Profile" description={`How your name and picture appear across ${BRAND_NAME}.`}>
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
        <SubmitButton loading={saveMutation.isPending} disabled={!isDirty}>
          Save profile
        </SubmitButton>
      </form>
    </SettingsCard>
  );
}
