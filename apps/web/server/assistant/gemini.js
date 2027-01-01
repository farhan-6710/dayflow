import { ASSISTANT_TOOLS } from "./tools";

// A free model, and not a setting on purpose: nothing can switch the assistant to a paid one
const MODEL = "gemini-3.5-flash-lite";
const GEMINI_URL = `https://generativelanguage.googleapis.com/v1beta/models/${MODEL}:streamGenerateContent?alt=sse`;

const TIMEOUT_MS = 30_000;

// What the assistant answers without a key, and with one that does not work. The user adds their own in Settings
export const ADD_KEY = "To use the assistant, add your Gemini API key in [Settings](/workspace/settings).";
export const REPLACE_KEY =
  "Your saved Gemini API key does not work. It may be wrong or expired. Replace it in [Settings](/workspace/settings).";

// An error whose message the user may see
function publicError(message) {
  return Object.assign(new Error(message), { publicMessage: message });
}

// An answer that we write ourselves, in the same shape as one of Gemini
export function answerWithText(text, onText) {
  onText(text);
  return { role: "model", parts: [{ text }] };
}

// Google answers a wrong or expired key with a 400 that names the reason, and a blocked one with a 401 or 403
const isKeyRefused = (status, text) => status === 401 || status === 403 || text.includes("API_KEY_INVALID");

// Gemini's answer is a stream of lines, such as `data: {…}`. Gives each one as soon as it is complete
async function* readEvents(body) {
  let buffer = "";
  for await (const text of body.pipeThrough(new TextDecoderStream())) {
    const lines = (buffer + text).split(/\r?\n/);
    buffer = lines.pop();
    for (const line of lines) {
      if (line.startsWith("data:")) yield JSON.parse(line.slice(5));
    }
  }
  if (buffer.startsWith("data:")) yield JSON.parse(buffer.slice(5));
}

const isPlainText = (part) => typeof part.text === "string" && !part.functionCall && !part.thought;

// Text arrives in many small parts. Join them, so the next question sends back one normal reply
function addPart(parts, part) {
  const last = parts.at(-1);
  if (last && isPlainText(last) && !last.thoughtSignature && isPlainText(part)) {
    return [...parts.slice(0, -1), { ...last, ...part, text: last.text + part.text }];
  }
  return [...parts, part];
}

// Ask the model once. `onText` gets each piece of the answer as it arrives.
// Returns the whole turn, which the browser sends back with the next question
export async function askGemini({ key, instructions, contents, onText, signal }) {
  const answer = await fetch(GEMINI_URL, {
    method: "POST",
    headers: { "Content-Type": "application/json", "x-goog-api-key": key },
    signal: AbortSignal.any([signal, AbortSignal.timeout(TIMEOUT_MS)]),
    body: JSON.stringify({
      systemInstruction: { parts: [{ text: instructions }] },
      contents,
      tools: ASSISTANT_TOOLS,
      generationConfig: { temperature: 0.3, maxOutputTokens: 1024 },
    }),
  });
  if (answer.status === 429) throw publicError("Your Gemini API key has reached its limit. Try again later.");
  if (!answer.ok) {
    // Some of Gemini's errors repeat the key
    const text = (await answer.text()).replaceAll(key, "");
    console.error(`Gemini answered ${answer.status}: ${text.slice(0, 300)}`);
    if (isKeyRefused(answer.status, text)) return answerWithText(REPLACE_KEY, onText);
    throw publicError("The assistant is unavailable right now. Try again in a moment.");
  }

  let parts = [];
  for await (const event of readEvents(answer.body)) {
    if (event.error) throw new Error(event.error.message);
    if (event.promptFeedback?.blockReason) throw publicError("That message was blocked. Try rephrasing it.");

    for (const part of event.candidates?.[0]?.content?.parts ?? []) {
      if (part.text && !part.thought) onText(part.text);
      parts = addPart(parts, part);
    }
  }

  // An empty part is not allowed in the next question
  const filledParts = parts.filter((part) => part.text || part.functionCall || part.thoughtSignature);
  if (!filledParts.length) throw publicError("The assistant had no answer. Try asking another way.");
  return { role: "model", parts: filledParts };
}
