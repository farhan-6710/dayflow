import { useEffect } from "react";

/** Browser tab close or refresh: only the browser's own prompt is possible here. */
export function useBeforeUnloadGuard(
  dirtyRef,
  allowLeaveRef,
) {
  // Let the browser ask before the tab closes
  useEffect(() => {
    function onBeforeUnload(event) {
      if (dirtyRef.current.length > 0 && !allowLeaveRef.current) {
        event.preventDefault();
      }
    }
    window.addEventListener("beforeunload", onBeforeUnload);
    return () => window.removeEventListener("beforeunload", onBeforeUnload);
  }, [dirtyRef, allowLeaveRef]);
}
