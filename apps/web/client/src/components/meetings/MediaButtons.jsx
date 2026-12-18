import { Mic, MicOff, Video, VideoOff } from "lucide-react";

import MediaButton from "@/components/meetings/MediaButton";

// The microphone and camera buttons, the same before and during the call
export default function MediaButtons({ stream, media, onToggle }) {
  return (
    <>
      <MediaButton
        name="microphone"
        isOn={media.mic}
        hasDevice={Boolean(stream?.getAudioTracks().length)}
        onIcon={Mic}
        offIcon={MicOff}
        onClick={() => onToggle("mic")}
      />
      <MediaButton
        name="camera"
        isOn={media.camera}
        hasDevice={Boolean(stream?.getVideoTracks().length)}
        onIcon={Video}
        offIcon={VideoOff}
        onClick={() => onToggle("camera")}
      />
    </>
  );
}
