import { isTauri } from "@tauri-apps/api/core";

/** True when running inside the Tauri desktop app (not the browser). */
export function isDesktopApp() {
  return isTauri();
}
