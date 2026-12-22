import { useAuth } from "@/hooks/auth/useAuth";
import { getAvatarUrl, getDisplayName, getInitials } from "@/utils/auth/userNameAndPicture";

// The name, initials and picture to show for the signed-in user
export function useSignedInUser() {
  const { user, profile } = useAuth();
  const displayName = getDisplayName(user, profile?.display_name);

  return {
    displayName,
    firstName: displayName.split(/\s+/)[0] || displayName,
    initials: getInitials(displayName),
    avatarUrl: getAvatarUrl(user, profile?.avatar_url),
    email: user?.email ?? "",
  };
}
