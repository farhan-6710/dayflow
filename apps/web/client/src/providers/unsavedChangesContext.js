import { createContext, useContext } from "react";

// Filled by UnsavedChangesProvider. Forms tell it when they have unsaved changes
export const UnsavedChangesContext = createContext(null);

export function useUnsavedChangesContext() {
  const context = useContext(UnsavedChangesContext);
  if (!context) {
    throw new Error("useUnsavedChangesContext must be used within UnsavedChangesProvider");
  }
  return context;
}
