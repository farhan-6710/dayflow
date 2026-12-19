import { useEffect, useState } from "react";

import { showToast } from "@/utils/shared/showToast";

// The person's shared screen, window or tab. `screenTrack` is its picture, or null when nothing is shared
export function useScreenShare() {
  const [screenTrack, setScreenTrack] = useState(null);

  // Stop the sharing when it is switched off or the meeting closes
  useEffect(() => () => screenTrack?.stop(), [screenTrack]);

  const stopScreen = () => setScreenTrack(null);

  // The browser asks what to share
  const startScreen = async () => {
    try {
      const stream = await navigator.mediaDevices.getDisplayMedia({ video: true });
      const [track] = stream.getVideoTracks();
      track.contentHint = "detail"; // keeps text sharp
      track.onended = stopScreen; // the browser's own "Stop sharing" button
      setScreenTrack(track);
    } catch (error) {
      // Cancelling is not an error
      if (error.name !== "NotAllowedError") showToast("error", "Couldn't share your screen. Please try again.");
    }
  };

  return { screenTrack, startScreen, stopScreen };
}
