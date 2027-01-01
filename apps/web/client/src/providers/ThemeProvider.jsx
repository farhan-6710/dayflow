import { useEffect } from "react";
import { ThemeProvider as NextThemesProvider, useTheme } from "next-themes";

import { BRAND_FAVICON } from "@/constants/brand/brandAssets";

/** Keeps the favicon in step with the theme. */
function ThemeFavicon() {
  const { resolvedTheme } = useTheme();

  // Swap the icon in the browser tab when the theme changes
  useEffect(() => {
    document
      .querySelector('link[rel="icon"][data-app-theme]')
      ?.setAttribute("href", resolvedTheme === "dark" ? BRAND_FAVICON.dark : BRAND_FAVICON.light);
  }, [resolvedTheme]);

  return null;
}

// Keeps the light or dark theme, for the whole app
export default function ThemeProvider({ children }) {
  return (
    <NextThemesProvider
      attribute="class"
      defaultTheme="system"
      enableSystem
      storageKey="DF-theme"
      disableTransitionOnChange
      // Client-rendered app: main.jsx applies the theme, so next-themes' inline script is inert.
      scriptProps={{ type: "application/json" }}
    >
      <ThemeFavicon />
      {children}
    </NextThemesProvider>
  );
}
