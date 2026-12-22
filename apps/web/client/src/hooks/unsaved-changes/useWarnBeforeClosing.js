import { useEffect } from "react";

import { isDesktopApp } from "@/utils/shared/platform";

/**
 * Asks before the browser tab or the desktop window closes while a form has unsaved changes. The browser only
 * allows its own prompt. On desktop, `onCloseRequested` gets a function that really closes the
 * window, so the app can show its unsaved-changes modal first.
 */
export function useWarnBeforeClosing(unsavedFormsRef, allowLeaveRef, onCloseRequested) {
  // Let the browser ask before the tab closes or reloads
  useEffect(() => {
    function onBeforeUnload(event) {
      if (unsavedFormsRef.current.length > 0 && !allowLeaveRef.current) {
        event.preventDefault();
      }
    }
    window.addEventListener("beforeunload", onBeforeUnload);
    return () => window.removeEventListener("beforeunload", onBeforeUnload);
  }, [unsavedFormsRef, allowLeaveRef]);

  // Ask before the desktop window closes
  useEffect(() => {
    if (!isDesktopApp()) {
      return;
    }

    let unlisten;
    let cancelled = false;

    (async () => {
      try {
        const { getCurrentWindow } = await import("@tauri-apps/api/window");
        const currentWindow = getCurrentWindow();
        unlisten = await currentWindow.onCloseRequested((event) => {
          if (unsavedFormsRef.current.length === 0 || allowLeaveRef.current) {
            return;
          }
          event.preventDefault();
          onCloseRequested(() => currentWindow.destroy());
        });
        if (cancelled) {
          unlisten();
        }
      } catch (error) {
        // The window API only exists inside the built desktop app.
        console.error("Desktop close guard unavailable", error);
      }
    })();

    return () => {
      cancelled = true;
      unlisten?.();
    };
  }, [unsavedFormsRef, allowLeaveRef, onCloseRequested]);
}
