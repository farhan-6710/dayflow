import { useIsPresent } from "framer-motion";

import { useRegisterUnsavedChanges } from "@/hooks/unsaved-changes/useRegisterUnsavedChanges";

type UseUnsavedDialogOptions = {
  id: string;
  isDirty: boolean;
  /** Adding something new, so the question says "Create" instead of "Save" */
  isCreate: boolean;
  onSave: () => Promise<void>;
  onClose: () => void;
};

// Returns the function a form dialog closes with. It asks first when the form has unsaved changes.
export function useUnsavedDialog({ id, isDirty, isCreate, onSave, onClose }: UseUnsavedDialogOptions) {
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
