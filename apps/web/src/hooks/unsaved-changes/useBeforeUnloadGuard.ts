import { useEffect, type RefObject } from "react";

import type { UnsavedChangesRegistration } from "@/types/unsaved-changes/unsavedChanges";

/** Browser tab close or refresh: only the browser's own prompt is possible here. */
export function useBeforeUnloadGuard(
  dirtyRef: RefObject<UnsavedChangesRegistration[]>,
  allowLeaveRef: RefObject<boolean>,
) {
  useEffect(() => {
    function onBeforeUnload(event: BeforeUnloadEvent) {
      if (dirtyRef.current.length > 0 && !allowLeaveRef.current) {
        event.preventDefault();
      }
    }
    window.addEventListener("beforeunload", onBeforeUnload);
    return () => window.removeEventListener("beforeunload", onBeforeUnload);
  }, [dirtyRef, allowLeaveRef]);
}
