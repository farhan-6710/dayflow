import { useCallback, useMemo, useRef, useState, type ReactNode } from "react";
import { useBlocker } from "react-router";

import { BRAND_NAME } from "@/constants/brand/brandManifest";
import UnsavedChangesModal from "@/components/unsaved-changes/UnsavedChangesModal";
import { UnsavedChangesContext } from "@/providers/unsavedChangesContext";
import type { UnsavedChangesConfirmOptions } from "@/types/unsaved-changes/unsavedChanges";
import { useBeforeUnloadGuard } from "@/hooks/unsaved-changes/useBeforeUnloadGuard";
import { useDesktopCloseGuard } from "@/hooks/unsaved-changes/useDesktopCloseGuard";
import { useUnsavedRegistry } from "@/hooks/unsaved-changes/useUnsavedRegistry";

const DEFAULT_TITLE = "Unsaved changes";
const DEFAULT_DESCRIPTION = "You have changes that haven't been saved. Save before leaving, or close without saving.";

export default function UnsavedChangesProvider({ children }: { children: ReactNode }) {
  const { dirtyRegistrations, dirtyRef, register, unregister } = useUnsavedRegistry();
  const [requested, setRequested] = useState<UnsavedChangesConfirmOptions | null>(null);
  const [loading, setLoading] = useState(false);

  const isDirty = dirtyRegistrations.length > 0;

  /** Lets a confirmed leave finish without re-triggering the route blocker while still dirty. */
  const allowLeaveRef = useRef(false);

  const blocker = useBlocker(
    ({ currentLocation, nextLocation }) =>
      dirtyRef.current.length > 0 &&
      !allowLeaveRef.current &&
      currentLocation.pathname + currentLocation.search !==
        nextLocation.pathname + nextLocation.search,
  );

  // A blocked route change opens the modal just like an explicit request.
  const pending: UnsavedChangesConfirmOptions | null =
    requested ??
    (blocker.state === "blocked" ? { proceed: () => blocker.proceed() } : null);

  const proceedWithLeave = useCallback(async (proceed: UnsavedChangesConfirmOptions["proceed"]) => {
    allowLeaveRef.current = true;
    try {
      await proceed();
    } finally {
      window.setTimeout(() => {
        allowLeaveRef.current = false;
      }, 500);
    }
  }, []);

  const confirmIfDirty = useCallback((options: UnsavedChangesConfirmOptions) => {
    if (dirtyRef.current.length === 0) {
      void options.proceed();
    } else {
      setRequested(options);
    }
  }, [dirtyRef]);

  const handleKeepEditing = () => {
    if (blocker.state === "blocked") {
      blocker.reset();
    }
    setRequested(null);
  };

  const handleDiscard = () => {
    if (pending) {
      setRequested(null);
      void proceedWithLeave(pending.proceed);
    }
  };

  const handleSave = async () => {
    if (!pending) {
      return;
    }
    setLoading(true);
    try {
      for (const registration of dirtyRef.current) {
        await registration.onSave();
      }
      setRequested(null);
      await proceedWithLeave(pending.proceed);
    } catch {
      // Keep the modal open to retry or discard. The form's save shows its own toast.
    } finally {
      setLoading(false);
    }
  };

  const requestDesktopClose = useCallback((closeWindow: () => Promise<void>) => {
    setRequested({
      title: DEFAULT_TITLE,
      description: `You have changes that haven't been saved. Save before closing ${BRAND_NAME}, or close without saving.`,
      proceed: closeWindow,
    });
  }, []);

  useBeforeUnloadGuard(dirtyRef, allowLeaveRef);
  useDesktopCloseGuard(dirtyRef, allowLeaveRef, requestDesktopClose);

  const value = useMemo(
    () => ({ isDirty, register, unregister, confirmIfDirty, leaveWithoutPrompt: proceedWithLeave }),
    [isDirty, register, unregister, confirmIfDirty, proceedWithLeave],
  );

  return (
    <UnsavedChangesContext.Provider value={value}>
      {children}
      <UnsavedChangesModal
        open={pending !== null}
        title={pending?.title ?? DEFAULT_TITLE}
        description={pending?.description ?? DEFAULT_DESCRIPTION}
        saveLabel={dirtyRegistrations.some((registration) => registration.isCreate) ? "Create" : "Save"}
        loading={loading}
        onKeepEditing={handleKeepEditing}
        onDiscard={handleDiscard}
        onSave={() => void handleSave()}
      />
    </UnsavedChangesContext.Provider>
  );
}
