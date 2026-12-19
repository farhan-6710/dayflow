import { useEffect, useRef } from "react";
import { MicOff } from "lucide-react";

import UserAvatar from "@/components/shared/UserAvatar";
import { cn } from "@/lib/utils";
import { getInitials } from "@/utils/auth/authUserDisplay";

// One person in a meeting: their camera, or the screen they share. Without both their initials show, and the sound goes on
// isMe: without sound, or you would hear yourself
export default function MeetingVideo({ stream, name, media, isMe = false, className }) {
  const videoRef = useRef(null);
  const hasPicture = media.camera || media.screen;

  // A stream can't be given to a video as an attribute
  useEffect(() => {
    videoRef.current.srcObject = stream;
  }, [stream]);

  return (
    <div className={cn("relative overflow-hidden bg-card", className)}>
      <video
        ref={videoRef}
        autoPlay
        playsInline
        muted={isMe}
        aria-label={isMe ? "Your camera" : `${name}'s ${media.screen ? "screen" : "camera"}`}
        className={cn("size-full", isMe ? "object-cover" : "object-contain", !hasPicture && "invisible")}
      />
      {!hasPicture && (
        <div className="absolute inset-0 grid place-items-center">
          <UserAvatar initials={getInitials(name)} className={isMe ? "size-10 text-sm" : "size-24 text-3xl"} />
        </div>
      )}
      <p
        className={cn(
          "absolute left-2 flex max-w-[50%] items-center gap-1.5 rounded-md bg-background/80 px-2 py-1 text-xs",
          isMe ? "bottom-2" : "top-2",
        )}
      >
        {!media.mic && <MicOff className="size-3.5 shrink-0" aria-label="Microphone off" />}
        <span className="truncate">{isMe ? "You" : name}</span>
      </p>
    </div>
  );
}
