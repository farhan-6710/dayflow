import { useCallback, useLayoutEffect, useMemo, useRef, useState } from "react";

import type { UnsavedChangesRegistration } from "@/types/unsaved-changes/unsavedChanges";

/**
 * The forms currently registered with the unsaved-changes guard. `dirtyRef` always holds the dirty
 * ones, so event handlers (route blocker, window close) read the latest list without re-subscribing.
 */
export function useUnsavedRegistry() {
  const [registrations, setRegistrations] = useState<Record<string, UnsavedChangesRegistration>>({});

  const dirtyRegistrations = useMemo(
    () => Object.values(registrations).filter((registration) => registration.isDirty),
    [registrations],
  );

  const dirtyRef = useRef(dirtyRegistrations);
  useLayoutEffect(() => {
    dirtyRef.current = dirtyRegistrations;
  }, [dirtyRegistrations]);

  const register = useCallback((registration: UnsavedChangesRegistration) => {
    setRegistrations((previous) => ({ ...previous, [registration.id]: registration }));
  }, []);

  const unregister = useCallback((id: string) => {
    setRegistrations((previous) => {
      if (!(id in previous)) {
        return previous;
      }
      const next = { ...previous };
      delete next[id];
      return next;
    });
  }, []);

  return { dirtyRegistrations, dirtyRef, register, unregister };
}
