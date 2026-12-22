import { useEffect, useLayoutEffect, useRef } from "react";

import { useUnsavedChangesContext } from "@/providers/unsavedChangesContext";

// Tells the app a form has unsaved changes, so leaving the page or closing the tab asks first.
export function useWarnBeforeLeaving({
  id,
  hasUnsavedChanges,
  isCreate = false,
  onSave,
}) {
  const { addForm, removeForm, askBeforeLeaving, leaveWithoutAsking } = useUnsavedChangesContext();

  // Keep the newest onSave, so saving always uses the latest values
  const onSaveRef = useRef(onSave);
  useLayoutEffect(() => {
    onSaveRef.current = onSave;
  }, [onSave]);

  // Tell the provider when this form changes
  useEffect(() => {
    addForm({ id, hasUnsavedChanges, isCreate, onSave: () => onSaveRef.current() });
    return () => removeForm(id);
  }, [id, hasUnsavedChanges, isCreate, addForm, removeForm]);

  return { askBeforeLeaving, leaveWithoutAsking };
}
