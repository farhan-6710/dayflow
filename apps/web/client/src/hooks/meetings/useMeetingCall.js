import { useEffect, useLayoutEffect, useRef, useState } from "react";

import { socket } from "@/lib/socket";
import { createPeerConnection } from "@/utils/meetings/createPeerConnection";

const ANSWER_MS = 10_000;

// What the other person is told: which of the three are on
const describeMedia = ({ media, screenTrack }) => ({ ...media, screen: screenTrack !== null });

// The video call while `isJoined`. The server introduces the two people, then their browsers talk directly
// screenTrack: the shared screen, sent in place of the camera, or null
// onRefused: the server said no, with its message. onReplaced: the same person joined in another tab
export function useMeetingCall({ meetingId, iceServers, stream, media, screenTrack, isJoined, onRefused, onReplaced }) {
  const [peer, setPeer] = useState(null); // the other person: { name, media }, null when alone
  const [remoteStream, setRemoteStream] = useState(null);
  const [isConnected, setIsConnected] = useState(false); // to the other person
  const [isOnline, setIsOnline] = useState(false); // to the server

  // Keep the newest values for the listeners below, which start only once
  const latest = useRef({});
  useLayoutEffect(() => {
    latest.current = { media, screenTrack, onRefused, onReplaced };
  }, [media, screenTrack, onRefused, onReplaced]);
  const connectionRef = useRef(null);

  // Join the meeting and connect to the other person, and leave when the screen closes
  useEffect(() => {
    if (!isJoined) return;
    const closeConnection = () => {
      connectionRef.current?.close();
      connectionRef.current = null;
      setRemoteStream(null);
      setIsConnected(false);
    };
    const openConnection = () => {
      closeConnection();
      connectionRef.current = createPeerConnection({
        iceServers,
        audio: stream.getAudioTracks()[0] ?? null,
        video: latest.current.screenTrack ?? stream.getVideoTracks()[0] ?? null,
        onSignal: (signal) => socket.emit("meeting:signal", signal),
        onStream: setRemoteStream,
        onState: (state) => setIsConnected(state === "connected"),
      });
    };

    // Runs on every (re)connection to the server. A lost call starts again from the beginning
    const join = () => {
      closeConnection();
      setIsOnline(true);
      const request = { meeting_id: meetingId, media: describeMedia(latest.current) };
      socket.timeout(ANSWER_MS).emit("meeting:join", request, (timedOut, answer) => {
        if (timedOut) return socket.connected && latest.current.onRefused("Couldn't reach the server. Please try again.");
        if (answer.error) return latest.current.onRefused(answer.error);
        setPeer(answer.peer);
      });
    };
    const onPeerJoined = (person) => {
      setPeer(person);
      openConnection();
      connectionRef.current.call();
    };
    const onSignal = (signal) => {
      if (!connectionRef.current && signal.description) openConnection();
      connectionRef.current?.receive(signal).catch((error) => console.error("Meeting connection:", error));
    };
    const onPeerLeft = () => {
      closeConnection();
      setPeer(null);
    };

    const listeners = {
      connect: join,
      disconnect: () => setIsOnline(false),
      "meeting:peer-joined": onPeerJoined,
      "meeting:signal": onSignal,
      "meeting:media": (peerMedia) => setPeer((current) => current && { ...current, media: peerMedia }),
      "meeting:peer-left": onPeerLeft,
      "meeting:replaced": () => latest.current.onReplaced(),
    };
    Object.entries(listeners).forEach(([event, listener]) => socket.on(event, listener));
    socket.connect();

    return () => {
      Object.entries(listeners).forEach(([event, listener]) => socket.off(event, listener));
      socket.disconnect();
      closeConnection();
      setPeer(null);
    };
  }, [isJoined, meetingId, iceServers, stream]);

  // Send the shared screen in place of the camera, and the camera again after it
  useEffect(() => {
    connectionRef.current?.sendVideo(screenTrack ?? stream?.getVideoTracks()[0] ?? null);
  }, [screenTrack, stream]);

  // Tell the other person when the microphone, camera or shared screen is switched
  useEffect(() => {
    if (isJoined && socket.connected) socket.emit("meeting:media", describeMedia({ media, screenTrack }));
  }, [isJoined, media, screenTrack]);

  return { peer, remoteStream, isConnected, isOnline };
}
