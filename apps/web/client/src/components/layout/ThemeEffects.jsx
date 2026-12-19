import { useEffect } from "react";
import { useTheme } from "next-themes";

import { BRAND_FAVICON } from "@/constants/brand/brandAssets";

/** Keeps the favicon in step with the theme. */
export default function ThemeEffects() {
  const { resolvedTheme } = useTheme();

  // Swap the icon in the browser tab when the theme changes
  useEffect(() => {
    document
      .querySelector('link[rel="icon"][data-app-theme]')
      ?.setAttribute("href", resolvedTheme === "dark" ? BRAND_FAVICON.dark : BRAND_FAVICON.light);
  }, [resolvedTheme]);

  return null;
}
