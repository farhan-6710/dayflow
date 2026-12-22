import { useIsPresent } from "framer-motion";

import { useWarnBeforeLeaving } from "@/hooks/unsaved-changes/useWarnBeforeLeaving";

// Returns the function a form dialog closes with. It asks first when the form has unsaved changes.
// isCreate: adding something new, so the question says "Create" instead of "Save"
export function useCloseFormDialog({ id, hasUnsavedChanges, isCreate, onSave, onClose }) {
  // A dialog that is fading out is already saved or discarded, so it never asks
  const isOpen = useIsPresent();
  const { askBeforeLeaving } = useWarnBeforeLeaving({ id, hasUnsavedChanges: isOpen && hasUnsavedChanges, isCreate, onSave });

  return () =>
    askBeforeLeaving({
      proceed: onClose,
      description: isCreate
        ? "This hasn't been created yet. Create it, or close without saving."
        : "You have changes that haven't been saved. Save before closing, or close without saving.",
    });
}
