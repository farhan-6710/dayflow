import { StrictMode } from "react";
import { preload } from "react-dom";
import { createRoot } from "react-dom/client";

import App from "@/app/App";
import { BRAND_LOGO_ICON } from "@/constants/brand/brandAssets";
import "@/lib/axios";
import "./index.css";

// Set the theme before first paint so dark users don't get a light flash: the saved choice, else the device's.
let isDark = matchMedia("(prefers-color-scheme: dark)").matches;
try {
  const saved = localStorage.getItem("DF-theme");
  // next-themes stores "system" until the user picks.
  isDark = saved === "dark" || saved === "light" ? saved === "dark" : isDark;
} catch {
  // Storage blocked: follow the device.
}
document.documentElement.classList.add(isDark ? "dark" : "light");

// Load the logo first, so it is ready when the opening animation shows it
preload(isDark ? BRAND_LOGO_ICON.dark : BRAND_LOGO_ICON.light, { as: "image", fetchPriority: "high" });

createRoot(document.getElementById("root")).render(
  <StrictMode>
    <App />
  </StrictMode>,
);
