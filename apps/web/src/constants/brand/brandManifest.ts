import { BRAND } from "../../../../../brand_manifest";

/**
 * DayFlow brand & product positioning — single source of truth for web + mobile.
 * Edit `brand_manifest.ts` at the repo root; do not duplicate copy.
 */
export const brandManifest = BRAND;

export type BrandPortalKey = keyof typeof brandManifest.portals;

export const BRAND_NAME = brandManifest.name;
export const BRAND_TAGLINE = brandManifest.tagline;
export const BRAND_DESCRIPTION = brandManifest.description;
/** The in-app assistant. The Edge Function keeps its own copy (supabase/functions/assistant/assistantInstructions.ts). */
export const BRAND_ASSISTANT_NAME = brandManifest.assistant.name;
/** Production origin, used when `VITE_APP_ORIGIN` is not set. */
export const BRAND_SITE_URL = brandManifest.siteUrl;
