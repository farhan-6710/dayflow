import { useState } from "react";

import MeetingLobby from "@/components/meetings/MeetingLobby";
import MeetingRoom from "@/components/meetings/MeetingRoom";
import { useLocalMedia } from "@/hooks/meetings/useLocalMedia";
import { useMeetingCall } from "@/hooks/meetings/useMeetingCall";

// First the camera check, then the call. Closing this component stops the camera and ends the call
// onEnd: called with the sentence that says why it ended
export default function MeetingCall({ meeting, backPath, onEnd }) {
  const [isJoined, setIsJoined] = useState(false);
  const [error, setError] = useState(null);
  const { stream, problem, media, toggle } = useLocalMedia();

  const call = useMeetingCall({
    meetingId: meeting.id,
    iceServers: meeting.ice_servers,
    stream,
    media,
    isJoined,
    onRefused: (message) => {
      setError(message);
      setIsJoined(false);
    },
    onReplaced: () => onEnd("You joined this meeting in another tab."),
  });

  const join = () => {
    setError(null);
    setIsJoined(true);
  };

  if (!isJoined) {
    return (
      <MeetingLobby
        meeting={meeting}
        backPath={backPath}
        stream={stream}
        problem={problem}
        media={media}
        onToggle={toggle}
        error={error}
        onJoin={join}
      />
    );
  }

  return (
    <MeetingRoom
      meeting={meeting}
      stream={stream}
      media={media}
      onToggle={toggle}
      call={call}
      onLeave={() => onEnd("You left the meeting.")}
    />
  );
}
