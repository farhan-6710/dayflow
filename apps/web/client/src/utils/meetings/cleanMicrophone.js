import { GtcrnWorkletNode, loadGtcrn } from "@sapphi-red/web-noise-suppressor";
import wasmUrl from "@sapphi-red/web-noise-suppressor/gtcrn.wasm?url";
import workletUrl from "@sapphi-red/web-noise-suppressor/gtcrnWorklet.js?url";

// Takes typing and background sounds out of the microphone, on this computer. The browser's own filter leaves
// typing in. Answers with the stream to send, and `close` to switch the filter off
export async function cleanMicrophone(stream) {
  const context = new AudioContext({ sampleRate: 48_000 }); // the filter needs this rate
  const close = () => context.close();
  if (stream.getAudioTracks().length === 0) return { stream, close };

  // Without a click on the page yet, the browser keeps the sound paused. "Join now" starts it
  window.addEventListener("click", () => context.state === "suspended" && context.resume(), { once: true });

  try {
    const [wasmBinary] = await Promise.all([loadGtcrn({ url: wasmUrl }), context.audioWorklet.addModule(workletUrl)]);
    const microphone = context.createMediaStreamSource(stream);
    const filter = new GtcrnWorkletNode(context, { wasmBinary, maxChannels: 1 });
    const output = context.createMediaStreamDestination();
    microphone.connect(filter).connect(output);
    // If the filter stops working, send the sound as it is
    filter.onprocessorerror = () => microphone.connect(output);
    return { stream: new MediaStream([...stream.getVideoTracks(), ...output.stream.getAudioTracks()]), close };
  } catch (error) {
    console.error("Noise filter:", error);
    return { stream, close };
  }
}
