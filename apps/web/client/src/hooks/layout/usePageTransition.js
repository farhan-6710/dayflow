import { useEffect, useRef, useState } from "react";
import { useReducedMotion } from "framer-motion";
import { useLocation, useNavigate } from "react-router";

import { ROUTE_TRANSITION_ANIMATION as ANIM } from "@/constants/layout/pageTransition";
import { useUserSettings } from "@/hooks/settings/useUserSettings";
import { useUnsavedChangesContext } from "@/providers/unsavedChangesContext";

/** The in-app destination of a plain left click on a link, or null to let the click through. */
function transitionTarget(event, currentPathname) {
  if (event.defaultPrevented || event.button !== 0) {
    return null;
  }
  if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) {
    return null;
  }
  const anchor = event.target instanceof Element ? event.target.closest("a[href]") : null;
  if (!(anchor instanceof HTMLAnchorElement) || anchor.hasAttribute("download")) {
    return null;
  }
  if (anchor.target && anchor.target !== "_self") {
    return null;
  }
  const url = new URL(anchor.href, window.location.href);
  if (url.origin !== window.location.origin || url.pathname === currentPathname) {
    return null;
  }
  return url.pathname + url.search + url.hash;
}

/**
 * Plays the shutter transition on every in-app link click: closes the shutters,
 * navigates once they meet, and reports `false` again when the new route has rendered.
 */
export function usePageTransition() {
  const [isNavigating, setIsNavigating] = useState(false);
  const navigate = useNavigate();
  const location = useLocation();
  const reducedMotion = useReducedMotion();
  const { hasUnsavedChanges } = useUnsavedChangesContext();
  const enabled = useUserSettings().settings.page_transitions && !reducedMotion;

  const stateRef = useRef({ pathname: location.pathname, hasUnsavedChanges, enabled, busy: false });
  // Keep the newest values for the click listener below
  useEffect(() => {
    stateRef.current = { ...stateRef.current, pathname: location.pathname, hasUnsavedChanges, enabled };
  }, [location.pathname, hasUnsavedChanges, enabled]);

  // Catch clicks on links, play the shutters first, then change the page
  useEffect(() => {
    let pushTimer;

    function onClick(event) {
      const state = stateRef.current;
      // Forms with unsaved changes keep their unsaved-changes prompt; the setting or reduced motion turns it off.
      if (state.hasUnsavedChanges || !state.enabled) {
        return;
      }
      const target = transitionTarget(event, state.pathname);
      if (!target) {
        return;
      }
      // Stops the router link's own navigation; its other click handlers still run.
      event.preventDefault();
      if (state.busy) {
        return;
      }
      stateRef.current = { ...state, busy: true };
      setIsNavigating(true);
      pushTimer = window.setTimeout(() => navigate(target), ANIM.ROUTER_PUSH_DELAY_MS);
    }

    // Capture phase, so it runs before React Router's link handler.
    document.addEventListener("click", onClick, true);
    return () => {
      document.removeEventListener("click", onClick, true);
      window.clearTimeout(pushTimer);
    };
  }, [navigate]);

  // The new page is there, so the transition is over
  useEffect(() => {
    stateRef.current = { ...stateRef.current, busy: false };
    // eslint-disable-next-line react-hooks/set-state-in-effect -- the new route has rendered
    setIsNavigating(false);
  }, [location.key]);

  return isNavigating;
}
