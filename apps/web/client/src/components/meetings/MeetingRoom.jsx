import { PhoneOff } from "lucide-react";

import CopyMeetingLink from "@/components/meetings/CopyMeetingLink";
import MediaButtons from "@/components/meetings/MediaButtons";
import MeetingVideo from "@/components/meetings/MeetingVideo";
import ScreenShareButton from "@/components/meetings/ScreenShareButton";
import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";

// The call: the other person fills the screen, you are in the corner
// call: the answer of useMeetingCall
export default function MeetingRoom({
  meeting,
  stream,
  media,
  onToggle,
  isSharing,
  onStartSharing,
  onStopSharing,
  call,
  onLeave,
}) {
  const { peer, remoteStream, isConnected, isOnline } = call;
  const isPeerSharing = peer?.media.screen ?? false;

  // One line about what is happening. Empty while the call is fine
  let status = "";
  if (!isOnline) {
    status = "Connecting to the meeting…";
  } else if (!peer) {
    status = "Waiting for the other person to join.";
  } else if (!isConnected) {
    status = `Connecting to ${peer.name}…`;
  }

  return (
    <main className="fixed inset-0 bg-background text-foreground">
      <h1 className="sr-only">{meeting.title}</h1>
      {/* A shared screen stays above the buttons and your own picture, so nothing covers it */}
      {peer && (
        <MeetingVideo
          stream={remoteStream}
          name={peer.name}
          media={peer.media}
          className={cn("w-full", isPeerSharing ? "h-[calc(100%-6.5rem)]" : "h-full")}
        />
      )}
      <div className="absolute inset-x-0 top-1/3 flex flex-col items-center gap-4 px-4">
        <p role="status" className={status ? "rounded-lg bg-background/80 px-3 py-2 text-center" : "sr-only"}>
          {status}
        </p>
        {isOnline && !peer && <CopyMeetingLink meetingId={meeting.id} />}
      </div>
      <MeetingVideo
        stream={stream}
        name={meeting.my_name}
        media={media}
        isMe
        className={cn(
          "absolute top-4 right-4 aspect-video w-36 rounded-xl border border-border shadow-lg sm:top-auto sm:bottom-4",
          !isPeerSharing && "sm:w-60",
        )}
      />
      <div className="absolute inset-x-0 bottom-6 flex justify-center gap-3">
        <MediaButtons stream={stream} media={media} onToggle={onToggle} />
        <ScreenShareButton isSharing={isSharing} onStart={onStartSharing} onStop={onStopSharing} />
        <Button type="button" variant="destructive" className="h-12 rounded-full px-5 dark:bg-destructive" onClick={onLeave}>
          <PhoneOff aria-hidden="true" />
          Leave
        </Button>
      </div>
    </main>
  );
}
