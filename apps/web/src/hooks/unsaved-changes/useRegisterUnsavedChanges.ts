import { useEffect, useLayoutEffect, useRef } from "react";

import { useUnsavedChangesContext } from "@/providers/unsavedChangesContext";

type UseRegisterUnsavedChangesOptions = {
  id: string;
  isDirty: boolean;
  isCreate?: boolean;
  onSave: () => Promise<void>;
};

// Tells the app a form has unsaved changes, so leaving the page or closing the tab asks first.
export function useRegisterUnsavedChanges({
  id,
  isDirty,
  isCreate = false,
  onSave,
}: UseRegisterUnsavedChangesOptions) {
  const { register, unregister, confirmIfDirty, leaveWithoutPrompt } = useUnsavedChangesContext();

  // Keep the newest onSave, so saving always uses the latest values
  const onSaveRef = useRef(onSave);
  useLayoutEffect(() => {
    onSaveRef.current = onSave;
  }, [onSave]);

  useEffect(() => {
    register({ id, isDirty, isCreate, onSave: () => onSaveRef.current() });
    return () => unregister(id);
  }, [id, isDirty, isCreate, register, unregister]);

  return { confirmIfDirty, leaveWithoutPrompt };
}
