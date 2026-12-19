import { useEffect, useState } from "react";

import { cleanMicrophone } from "@/utils/meetings/cleanMicrophone";
import { openLocalMedia } from "@/utils/meetings/openLocalMedia";

// The person's own camera and microphone, open as long as the screen is. `stream` is null while they open
export function useLocalMedia() {
  const [stream, setStream] = useState(null);
  const [problem, setProblem] = useState(null);
  const [media, setMedia] = useState({ mic: false, camera: false });

  // Open the camera and microphone, and switch them off when the screen closes
  useEffect(() => {
    let closed = false;
    let stop = () => {};

    const start = async () => {
      const opened = await openLocalMedia();
      const cleaned = await cleanMicrophone(opened.stream);
      stop = () => {
        opened.stream.getTracks().forEach((track) => track.stop());
        cleaned.close();
      };
      if (closed) return stop(); // left before the permission was given
      setStream(cleaned.stream);
      setProblem(opened.problem);
      setMedia({ mic: opened.stream.getAudioTracks().length > 0, camera: opened.stream.getVideoTracks().length > 0 });
    };
    start();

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
