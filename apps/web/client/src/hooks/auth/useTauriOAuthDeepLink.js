import { getCurrent, onOpenUrl } from "@tauri-apps/plugin-deep-link";
import { useEffect } from "react";

import { handleDesktopOAuthCallback } from "@/utils/auth/oauthDesktop";
import { isDesktopApp } from "@/utils/shared/platform";

/** Listens for `dayflow://` OAuth callbacks while the desktop app is open. */
export function useTauriOAuthDeepLink() {
  // Only in the desktop app: finish the sign-in when the browser sends the user back
  useEffect(() => {
    if (!isDesktopApp()) {
      return;
    }

    const handleUrls = (urls) => {
      for (const url of urls) {
        handleDesktopOAuthCallback(url);
      }
    };

    getCurrent()
      .then((urls) => {
        if (urls?.length) {
          handleUrls(urls);
        }
      })
      .catch(() => {
        /* deep links unavailable until the app is installed */
      });

    let unlisten;

    onOpenUrl((urls) => {
      handleUrls(urls);
    }).then((off) => {
      unlisten = off;
    });

    return () => {
      unlisten?.();
    };
  }, []);
}
