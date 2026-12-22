import { useCallback, useRef, useState } from "react";
import { useBlocker } from "react-router";

import { BRAND_NAME } from "@/constants/brand/brandManifest";
import UnsavedChangesModal from "@/components/shared/UnsavedChangesModal";
import { UnsavedChangesContext } from "@/providers/unsavedChangesContext";
import { useWarnBeforeClosing } from "@/hooks/unsaved-changes/useWarnBeforeClosing";
import { useUnsavedForms } from "@/hooks/unsaved-changes/useUnsavedForms";

const DEFAULT_TITLE = "Unsaved changes";
const DEFAULT_DESCRIPTION = "You have changes that haven't been saved. Save before leaving, or close without saving.";

// Asks before leaving a form with unsaved changes, for the whole app
export default function UnsavedChangesProvider({ children }) {
  const { unsavedForms, unsavedFormsRef, addForm, removeForm } = useUnsavedForms();
  const [requested, setRequested] = useState(null);
  const [loading, setLoading] = useState(false);

  const hasUnsavedChanges = unsavedForms.length > 0;

  /** Lets a confirmed leave finish without re-triggering the route blocker while still unsaved. */
  const allowLeaveRef = useRef(false);

  const blocker = useBlocker(
    ({ currentLocation, nextLocation }) =>
      unsavedFormsRef.current.length > 0 &&
      !allowLeaveRef.current &&
      currentLocation.pathname + currentLocation.search !==
        nextLocation.pathname + nextLocation.search,
  );

  // A blocked route change opens the modal just like an explicit request.
  const pending =
    requested ??
    (blocker.state === "blocked" ? { proceed: () => blocker.proceed() } : null);

  const leaveWithoutAsking = useCallback(async (proceed) => {
    allowLeaveRef.current = true;
    try {
      await proceed();
    } finally {
      window.setTimeout(() => {
        allowLeaveRef.current = false;
      }, 500);
    }
  }, []);

  const askBeforeLeaving = useCallback((options) => {
    if (unsavedFormsRef.current.length === 0) {
      options.proceed();
    } else {
      setRequested(options);
    }
  }, [unsavedFormsRef]);

  const handleKeepEditing = () => {
    if (blocker.state === "blocked") {
      blocker.reset();
    }
    setRequested(null);
  };

  const handleDiscard = () => {
    if (pending) {
      setRequested(null);
      leaveWithoutAsking(pending.proceed);
    }
  };

  const handleSave = async () => {
    if (!pending) {
      return;
    }
    setLoading(true);
    try {
      for (const form of unsavedFormsRef.current) {
        await form.onSave();
      }
      setRequested(null);
      await leaveWithoutAsking(pending.proceed);
    } catch {
      // Keep the modal open to retry or discard. The form's save shows its own toast.
    } finally {
      setLoading(false);
    }
  };

  const requestDesktopClose = useCallback((closeWindow) => {
    setRequested({
      title: DEFAULT_TITLE,
      description: `You have changes that haven't been saved. Save before closing ${BRAND_NAME}, or close without saving.`,
      proceed: closeWindow,
    });
  }, []);

  useWarnBeforeClosing(unsavedFormsRef, allowLeaveRef, requestDesktopClose);

  const value = { hasUnsavedChanges, addForm, removeForm, askBeforeLeaving, leaveWithoutAsking };

  return (
    <UnsavedChangesContext.Provider value={value}>
      {children}
      <UnsavedChangesModal
        open={pending !== null}
        title={pending?.title ?? DEFAULT_TITLE}
        description={pending?.description ?? DEFAULT_DESCRIPTION}
        saveLabel={unsavedForms.some((form) => form.isCreate) ? "Create" : "Save"}
        loading={loading}
        onKeepEditing={handleKeepEditing}
        onDiscard={handleDiscard}
        onSave={handleSave}
      />
    </UnsavedChangesContext.Provider>
  );
}
