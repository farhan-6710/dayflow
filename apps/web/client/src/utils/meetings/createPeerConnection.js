// Enough for a sharp HD picture
const MAX_VIDEO_BITRATE = 2_500_000;

// Keep the picture sharp. Browsers shrink it by default when they are unsure about the connection,
// now a slow one gets fewer frames instead
function keepVideoSharp(sender) {
  const settings = sender?.getParameters();
  if (!settings?.encodings?.length) return;
  const encodings = settings.encodings.map((encoding) => ({ ...encoding, maxBitrate: MAX_VIDEO_BITRATE }));
  sender.setParameters({ ...settings, encodings, degradationPreference: "maintain-resolution" }).catch((error) => console.error("Video quality:", error));
}

// The direct connection to the other person's browser (WebRTC).
// video: the picture to send first, the camera or the shared screen. onSignal: sends a message to the other browser.
// onStream: their picture and sound. onState: "connected", "failed", …
export function createPeerConnection({ iceServers, audio, video, onSignal, onStream, onState }) {
  const connection = new RTCPeerConnection({ iceServers });
  const remoteStream = new MediaStream();
  let tracks = { audio, video };

  connection.onicecandidate = ({ candidate }) => candidate && onSignal({ candidate });
  connection.ontrack = ({ track }) => {
    remoteStream.addTrack(track);
    onStream(remoteStream);
  };
  connection.onconnectionstatechange = () => {
    onState(connection.connectionState);
    if (connection.connectionState === "connected") keepVideoSharp(videoSender());
    // Looks for a new way to each other, such as after a change of network. Only the caller has the handler below
    if (connection.connectionState === "failed" && connection.onnegotiationneeded) connection.restartIce();
  };

  const videoSender = () => connection.getTransceivers().find(({ receiver }) => receiver.track.kind === "video")?.sender;

  // Switch between the camera and the shared screen. The call goes on without connecting again
  function sendVideo(track) {
    tracks = { ...tracks, video: track };
    videoSender()?.replaceTrack(track).catch((error) => console.error("Meeting video:", error));
  }

  // The person who was there first calls. Both lines always open, so sound works without a camera
  function call() {
    connection.onnegotiationneeded = async () => {
      await connection.setLocalDescription();
      onSignal({ description: connection.localDescription });
    };
    ["audio", "video"].forEach((kind) => {
      connection.addTransceiver(tracks[kind] ?? kind, { direction: "sendrecv" });
    });
  }

  // A message from the other browser: their call, their answer, or an address to reach them at
  async function receive({ description, candidate }) {
    if (candidate) return connection.addIceCandidate(candidate);

    await connection.setRemoteDescription(description);
    if (description.type !== "offer") return;

    const lines = connection.getTransceivers();
    await Promise.all(lines.map(({ sender, receiver }) => sender.replaceTrack(tracks[receiver.track.kind])));
    lines.forEach((line) => {
      line.direction = "sendrecv";
    });
    await connection.setLocalDescription();
    onSignal({ description: connection.localDescription });
  }

  return { call, receive, sendVideo, close: () => connection.close() };
}
