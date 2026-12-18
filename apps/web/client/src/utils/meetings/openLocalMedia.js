// HD. More would need a faster connection than many people have
const VIDEO = { width: { ideal: 1280 }, height: { ideal: 720 }, frameRate: { ideal: 30 }, facingMode: "user" };
const AUDIO = { echoCancellation: true, noiseSuppression: true, autoGainControl: true };

const open = (constraints) => navigator.mediaDevices.getUserMedia(constraints).catch(() => null);

// Opens the camera and microphone. When one is missing or blocked the other still works, and with neither
// the stream is empty. `problem` says what is wrong, or is null
export async function openLocalMedia() {
  if (!navigator.mediaDevices) {
    return { stream: new MediaStream(), problem: "This browser can't use your camera here. You can still join and listen." };
  }

  const both = await open({ video: VIDEO, audio: AUDIO });
  if (both) return { stream: both, problem: null };

  const sound = await open({ audio: AUDIO });
  if (sound) {
    return { stream: sound, problem: "Your camera is blocked, missing or in use by another app. You can join with sound only." };
  }

  const picture = await open({ video: VIDEO });
  if (picture) {
    return { stream: picture, problem: "Your microphone is blocked, missing or in use by another app. Others can't hear you." };
  }

  return {
    stream: new MediaStream(),
    problem: "Your camera and microphone are blocked or missing. Allow them in your browser's address bar and reload, or join to listen.",
  };
}
