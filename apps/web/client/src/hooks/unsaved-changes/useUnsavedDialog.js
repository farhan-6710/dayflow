import { useIsPresent } from "framer-motion";

import { useRegisterUnsavedChanges } from "@/hooks/unsaved-changes/useRegisterUnsavedChanges";

// Returns the function a form dialog closes with. It asks first when the form has unsaved changes.
// isCreate: adding something new, so the question says "Create" instead of "Save"
export function useUnsavedDialog({ id, isDirty, isCreate, onSave, onClose }) {
  // A dialog that is fading out is already saved or discarded, so it never asks
  const isOpen = useIsPresent();
  const { confirmIfDirty } = useRegisterUnsavedChanges({ id, isDirty: isOpen && isDirty, isCreate, onSave });

  return () =>
    confirmIfDirty({
      proceed: onClose,
      description: isCreate
        ? "This hasn't been created yet. Create it, or close without saving."
        : "You have changes that haven't been saved. Save before closing, or close without saving.",
    });
}
