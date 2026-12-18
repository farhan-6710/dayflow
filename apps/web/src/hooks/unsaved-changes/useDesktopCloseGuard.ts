import { useEffect, type RefObject } from "react";

import type { UnsavedChangesRegistration } from "@/types/unsaved-changes/unsavedChanges";
import { isDesktopApp } from "@/utils/shared/platform";

/**
 * Desktop app window close: stop it while a form is dirty and call `onCloseRequested` with a
 * function that really closes the window, so the shell can show its unsaved-changes modal first.
 */
export function useDesktopCloseGuard(
  dirtyRef: RefObject<UnsavedChangesRegistration[]>,
  allowLeaveRef: RefObject<boolean>,
  onCloseRequested: (closeWindow: () => Promise<void>) => void,
) {
  useEffect(() => {
    if (!isDesktopApp()) {
      return;
    }

    let unlisten: (() => void) | undefined;
    let cancelled = false;

    void (async () => {
      try {
        const { getCurrentWindow } = await import("@tauri-apps/api/window");
        const currentWindow = getCurrentWindow();
        unlisten = await currentWindow.onCloseRequested((event) => {
          if (dirtyRef.current.length === 0 || allowLeaveRef.current) {
            return;
          }
          event.preventDefault();
          onCloseRequested(() => currentWindow.destroy());
        });
        if (cancelled) {
          unlisten();
        }
      } catch (error) {
        // The window API only exists inside the built desktop shell.
        console.error("Desktop close guard unavailable", error);
      }
    })();

    return () => {
      cancelled = true;
      unlisten?.();
    };
  }, [dirtyRef, allowLeaveRef, onCloseRequested]);
}
