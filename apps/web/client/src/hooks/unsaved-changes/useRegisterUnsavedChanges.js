import { useEffect, useLayoutEffect, useRef } from "react";

import { useUnsavedChangesContext } from "@/providers/unsavedChangesContext";

// Tells the app a form has unsaved changes, so leaving the page or closing the tab asks first.
export function useRegisterUnsavedChanges({
  id,
  isDirty,
  isCreate = false,
  onSave,
}) {
  const { register, unregister, confirmIfDirty, leaveWithoutPrompt } = useUnsavedChangesContext();

  // Keep the newest onSave, so saving always uses the latest values
  const onSaveRef = useRef(onSave);
  useLayoutEffect(() => {
    onSaveRef.current = onSave;
  }, [onSave]);

  // Tell the provider when this form changes
  useEffect(() => {
    register({ id, isDirty, isCreate, onSave: () => onSaveRef.current() });
    return () => unregister(id);
  }, [id, isDirty, isCreate, register, unregister]);

  return { confirmIfDirty, leaveWithoutPrompt };
}
