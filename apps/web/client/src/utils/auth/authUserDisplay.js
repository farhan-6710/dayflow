export function getDisplayName(user, profileName) {
  const fromProfile = profileName?.trim();
  if (fromProfile) {
    return fromProfile;
  }
  if (!user) {
    return "Guest";
  }
  return user.full_name?.trim() || user.email?.split("@")[0] || "User";
}

export function getInitials(name) {
  const parts = name.trim().split(/\s+/).filter(Boolean);
  const first = parts[0]?.[0] ?? "";
  const last = parts.length > 1 ? (parts[parts.length - 1]?.[0] ?? "") : (parts[0]?.[1] ?? "");
  return `${first}${last}`.toUpperCase();
}

export function getAvatarUrl(user, profileAvatar) {
  return profileAvatar || user?.avatar_url || null;
}
