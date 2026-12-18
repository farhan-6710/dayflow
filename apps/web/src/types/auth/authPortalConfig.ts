import type { BrandPortalKey } from "@/constants/brand/brandManifest";
import type { DayflowImageName } from "@/constants/shared/dayflowImages";

/** What differs between the workspace and client-portal auth screens. */
export type AuthPortalConfig = {
  portal: BrandPortalKey;
  authPath: string;
  homePath: string;
  illustration: DayflowImageName;
  showDemoLogin: boolean;
  signInDescription: string;
  signUpDescription: string;
  resetDescription: string;
};
