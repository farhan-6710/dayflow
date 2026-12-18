import { createContext, useContext } from "react";

import type { UnsavedChangesContextValue } from "@/types/unsaved-changes/unsavedChanges";

export const UnsavedChangesContext = createContext<UnsavedChangesContextValue | null>(null);

export function useUnsavedChangesContext(): UnsavedChangesContextValue {
  const context = useContext(UnsavedChangesContext);
  if (!context) {
    throw new Error("useUnsavedChangesContext must be used within UnsavedChangesProvider");
  }
  return context;
}
