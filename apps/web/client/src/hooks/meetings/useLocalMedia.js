import { useEffect, useState } from "react";

import { openLocalMedia } from "@/utils/meetings/openLocalMedia";

// The person's own camera and microphone, open as long as the screen is. `stream` is null while they open
export function useLocalMedia() {
  const [stream, setStream] = useState(null);
  const [problem, setProblem] = useState(null);
  const [media, setMedia] = useState({ mic: false, camera: false });

  // Open the camera and microphone, and switch them off when the screen closes
  useEffect(() => {
    let closed = false;
    let opened = null;
    const stop = () => opened?.getTracks().forEach((track) => track.stop());

    openLocalMedia().then((result) => {
      opened = result.stream;
      if (closed) return stop(); // left before the permission was given
      setStream(result.stream);
      setProblem(result.problem);
      setMedia({ mic: result.stream.getAudioTracks().length > 0, camera: result.stream.getVideoTracks().length > 0 });
    });

    return () => {
      closed = true;
      stop();
    };
  }, []);

  // Switch one off or on. The other side gets silence or a black picture at once
  const toggle = (name) => {
    const tracks = name === "mic" ? stream.getAudioTracks() : stream.getVideoTracks();
    const isOn = !tracks[0].enabled;
    tracks.forEach((track) => {
      track.enabled = isOn;
    });
    setMedia((current) => ({ ...current, [name]: isOn }));
  };

  return { stream, problem, media, toggle };
}
