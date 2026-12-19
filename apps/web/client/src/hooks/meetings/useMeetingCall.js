import { useEffect, useLayoutEffect, useRef, useState } from "react";

import { socket } from "@/lib/socket";
import { createPeerConnection } from "@/utils/meetings/createPeerConnection";

const ANSWER_MS = 10_000;

// The video call while `isJoined`. The server introduces the two people, then their browsers talk directly
// onRefused: the server said no, with its message. onReplaced: the same person joined in another tab
export function useMeetingCall({ meetingId, iceServers, stream, media, isJoined, onRefused, onReplaced }) {
  const [peer, setPeer] = useState(null); // the other person: { name, media }, null when alone
  const [remoteStream, setRemoteStream] = useState(null);
  const [isConnected, setIsConnected] = useState(false); // to the other person
  const [isOnline, setIsOnline] = useState(false); // to the server

  // Keep the newest values for the listeners below, which start only once
  const latest = useRef({ media, onRefused, onReplaced });
  useLayoutEffect(() => {
    latest.current = { media, onRefused, onReplaced };
  }, [media, onRefused, onReplaced]);

  // Join the meeting and connect to the other person, and leave when the screen closes
  useEffect(() => {
    if (!isJoined) return;
    let connection = null;

    const closeConnection = () => {
      connection?.close();
      connection = null;
      setRemoteStream(null);
      setIsConnected(false);
    };
    const openConnection = () => {
      closeConnection();
      connection = createPeerConnection({
        iceServers,
        stream,
        onSignal: (signal) => socket.emit("meeting:signal", signal),
        onStream: setRemoteStream,
        onState: (state) => setIsConnected(state === "connected"),
      });
    };

    // Runs on every (re)connection to the server. A lost call starts again from the beginning
    const join = () => {
      closeConnection();
      setIsOnline(true);
      const request = { meeting_id: meetingId, media: latest.current.media };
      socket.timeout(ANSWER_MS).emit("meeting:join", request, (timedOut, answer) => {
        if (timedOut) return socket.connected && latest.current.onRefused("Couldn't reach the server. Please try again.");
        if (answer.error) return latest.current.onRefused(answer.error);
        setPeer(answer.peer);
      });
    };
    const onPeerJoined = (person) => {
      setPeer(person);
      openConnection();
      connection.call();
    };
    const onSignal = (signal) => {
      if (!connection && signal.description) openConnection();
      connection?.receive(signal).catch((error) => console.error("Meeting connection:", error));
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

  // Tell the other person when the microphone or camera is switched
  useEffect(() => {
    if (isJoined && socket.connected) socket.emit("meeting:media", media);
  }, [isJoined, media]);

  return { peer, remoteStream, isConnected, isOnline };
}
