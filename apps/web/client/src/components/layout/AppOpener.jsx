import { useEffect, useState } from "react";
import { m, useReducedMotion } from "framer-motion";

import TransitionLogoMark from "@/components/layout/TransitionLogoMark";
import { APP_OPENER_ANIMATION as ANIM } from "@/constants/layout/routeTransition";
import { holdEntrances, releaseEntrances } from "@/lib/entranceMotion";

/** The opener plays once per visit. Moving between the website and the portals never plays it again. */
let hasPlayed = false;

/** First load (ShopNow's WindowOpener): closed shutters with the logo mark, then they open on the app. */
export default function AppOpener({ children }) {
  const reducedMotion = useReducedMotion();
  // Decided once. The "Page transitions" setting is only about moving between pages
  const [enabled] = useState(() => !reducedMotion && !hasPlayed);
  const [mountContent, setMountContent] = useState(false);
  const [animationFinished, setAnimationFinished] = useState(false);

  // Open the shutters step by step, once on the first load
  useEffect(() => {
    if (!enabled) {
      return;
    }
    // Runs before the content mounts, so its entrances wait for the shutters.
    holdEntrances();
    const mountTimer = window.setTimeout(() => setMountContent(true), ANIM.MOUNT_CONTENT_DELAY_MS);
    const releaseTimer = window.setTimeout(releaseEntrances, ANIM.RELEASE_ENTRANCES_DELAY_MS);
    const cleanupTimer = window.setTimeout(() => {
      hasPlayed = true;
      setAnimationFinished(true);
    }, ANIM.CLEANUP_DELAY_MS);
    return () => {
      window.clearTimeout(mountTimer);
      window.clearTimeout(releaseTimer);
      window.clearTimeout(cleanupTimer);
      releaseEntrances();
    };
  }, [enabled]);

  if (!enabled) {
    return children;
  }

  const shutterTransition = {
    duration: ANIM.SHUTTER.DURATION,
    delay: ANIM.SHUTTER.DELAY,
    ease: ANIM.SHUTTER.EASE,
  };
  const seamCover = {
    initial: { opacity: 1 },
    animate: { opacity: 0 },
    transition: { delay: ANIM.SHUTTER.DELAY, duration: 0.2 },
  };

  return (
    <>
      {mountContent && children}

      {!animationFinished && (
        <div className="pointer-events-none fixed inset-0 z-[100] flex flex-col" aria-hidden="true">
          <m.div
            initial={{ y: 0 }}
            animate={{ y: "-100%" }}
            transition={shutterTransition}
            className="relative w-full flex-1 border-b border-border bg-background"
          >
            {/* Hides the seam until the shutters open */}
            <m.div {...seamCover} className="absolute inset-x-0 -bottom-px h-px bg-background" />
          </m.div>

          <m.div
            initial={{ y: 0 }}
            animate={{ y: "100%" }}
            transition={shutterTransition}
            className="relative w-full flex-1 border-t border-border bg-background"
          >
            <m.div {...seamCover} className="absolute inset-x-0 -top-px h-px bg-background" />
          </m.div>

          <TransitionLogoMark timing={ANIM.MARK} />
        </div>
      )}
    </>
  );
}
