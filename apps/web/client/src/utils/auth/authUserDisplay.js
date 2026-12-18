function metadataString(user, key) {
  const value = user.user_metadata?.[key];
  return typeof value === "string" && value.trim() ? value : undefined;
}

export function getDisplayName(user, profileName) {
  const fromProfile = profileName?.trim();
  if (fromProfile) {
    return fromProfile;
  }
  if (!user) {
    return "Guest";
  }
  return (
    metadataString(user, "full_name") ??
    metadataString(user, "name") ??
    user.email?.split("@")[0] ??
    "User"
  );
}

export function getInitials(name) {
  const parts = name.trim().split(/\s+/).filter(Boolean);
  const first = parts[0]?.[0] ?? "";
  const last = parts.length > 1 ? (parts[parts.length - 1]?.[0] ?? "") : (parts[0]?.[1] ?? "");
  return `${first}${last}`.toUpperCase();
}

export function getAvatarUrl(user, profileAvatar) {
  if (profileAvatar) {
    return profileAvatar;
  }
  return user ? (metadataString(user, "avatar_url") ?? metadataString(user, "picture") ?? null) : null;
}

/** True when the user can sign in with email + password (signed up that way, or set one later). */
export function userHasPasswordLogin(user) {
  if (!user) {
    return false;
  }
  return (
    user.user_metadata?.password_set === true ||
    (user.identities ?? []).some((identity) => identity.provider === "email")
  );
}
