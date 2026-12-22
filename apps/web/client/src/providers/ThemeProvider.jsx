import { ThemeProvider as NextThemesProvider } from "next-themes";

import ThemeFavicon from "@/components/layout/ThemeFavicon";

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
