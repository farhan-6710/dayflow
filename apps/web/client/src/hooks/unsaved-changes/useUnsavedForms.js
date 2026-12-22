import { useCallback, useLayoutEffect, useRef, useState } from "react";

/**
 * The forms on screen that can have unsaved changes. `unsavedFormsRef` always holds the unsaved
 * ones, so event handlers (route blocker, window close) read the latest list without re-subscribing.
 */
export function useUnsavedForms() {
  const [forms, setForms] = useState({});

  const unsavedForms = Object.values(forms).filter((form) => form.hasUnsavedChanges);

  const unsavedFormsRef = useRef(unsavedForms);
  useLayoutEffect(() => {
    unsavedFormsRef.current = unsavedForms;
  });

  const addForm = useCallback((form) => {
    setForms((previous) => ({ ...previous, [form.id]: form }));
  }, []);

  const removeForm = useCallback((id) => {
    setForms((previous) => {
      if (!(id in previous)) {
        return previous;
      }
      const next = { ...previous };
      delete next[id];
      return next;
    });
  }, []);

  return { unsavedForms, unsavedFormsRef, addForm, removeForm };
}
