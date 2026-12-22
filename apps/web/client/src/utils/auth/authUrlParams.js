import { AUTH_FORM_TYPE_PARAM } from "@/constants/auth/auth";

export function buildAuthUrl(authPath, formType) {
  const params = new URLSearchParams({ [AUTH_FORM_TYPE_PARAM]: formType });
  return `${authPath}?${params.toString()}`;
}

/** The page a guard sent the visitor away from, or `fallback`. */
export function requestedPath(locationState, fallback) {
  const from = locationState?.from;
  return from?.pathname ? `${from.pathname}${from.search ?? ""}` : fallback;
}

/** Paths of this site only, so a crafted `next` can't redirect to another one. Browsers read "/\" as "//". */
export function safeNextPath(next, fallback) {
  return /^\/(?![/\\])/.test(next ?? "") ? next : fallback;
}
