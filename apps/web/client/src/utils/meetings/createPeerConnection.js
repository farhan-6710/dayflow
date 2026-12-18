// Enough for a sharp HD picture
const MAX_VIDEO_BITRATE = 2_500_000;

// Keep the picture sharp. Browsers shrink it by default when they are unsure about the connection,
// now a slow one gets fewer frames instead
function keepVideoSharp(connection) {
  const sender = connection.getSenders().find((item) => item.track?.kind === "video");
  const settings = sender?.getParameters();
  if (!settings?.encodings?.length) return;
  const encodings = settings.encodings.map((encoding) => ({ ...encoding, maxBitrate: MAX_VIDEO_BITRATE }));
  sender.setParameters({ ...settings, encodings, degradationPreference: "maintain-resolution" }).catch((error) => console.error("Video quality:", error));
}

// The direct connection to the other person's browser (WebRTC).
// onSignal: sends a message to the other browser. onStream: their picture and sound. onState: "connected", "failed", …
export function createPeerConnection({ iceServers, stream, onSignal, onStream, onState }) {
  const connection = new RTCPeerConnection({ iceServers });
  const remoteStream = new MediaStream();

  connection.onicecandidate = ({ candidate }) => candidate && onSignal({ candidate });
  connection.ontrack = ({ track }) => {
    remoteStream.addTrack(track);
    onStream(remoteStream);
  };
  connection.onconnectionstatechange = () => {
    onState(connection.connectionState);
    if (connection.connectionState === "connected") keepVideoSharp(connection);
    // Looks for a new way to each other, such as after a change of network. Only the caller has the handler below
    if (connection.connectionState === "failed" && connection.onnegotiationneeded) connection.restartIce();
  };

  // The person who was there first calls. Both lines always open, so sound works without a camera
  function call() {
    connection.onnegotiationneeded = async () => {
      await connection.setLocalDescription();
      onSignal({ description: connection.localDescription });
    };
    ["audio", "video"].forEach((kind) => {
      const track = stream.getTracks().find((item) => item.kind === kind);
      connection.addTransceiver(track ?? kind, { direction: "sendrecv" });
    });
  }

  // A message from the other browser: their call, their answer, or an address to reach them at
  async function receive({ description, candidate }) {
    if (candidate) return connection.addIceCandidate(candidate);

    await connection.setRemoteDescription(description);
    if (description.type !== "offer") return;

    const sent = connection.getSenders().map((sender) => sender.track);
    stream.getTracks().filter((track) => !sent.includes(track)).forEach((track) => connection.addTrack(track, stream));
    await connection.setLocalDescription();
    onSignal({ description: connection.localDescription });
  }

  return { call, receive, close: () => connection.close() };
}
