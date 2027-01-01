import { ADD_KEY, answerWithText, askGemini, REPLACE_KEY } from "../assistant/gemini";
import { buildInstructions } from "../assistant/instructions";
import { readAssistantKey } from "./assistantKeyController";

// Limits that keep one question cheap
const MAX_TURNS = 40;
const MAX_TEXT = 4_000;

// One turn of the chat, as the browser sends it
function isTurn(turn) {
  if (turn?.role !== "user" && turn?.role !== "model") return false;
  if (!Array.isArray(turn.parts) || !turn.parts.length) return false;
  return turn.role === "model" || turn.parts.every((part) => String(part?.text ?? "").length <= MAX_TEXT);
}

const shortText = (value, length) => (typeof value === "string" ? value.slice(0, length) : "");

// Answer a question with a stream of JSON lines: `text` pieces, then `done` with the whole turn, or `error`
export async function askAssistant(req, res) {
  const { contents, context } = req.body;
  if (!Array.isArray(contents) || !contents.length || contents.length > MAX_TURNS || !contents.every(isTurn)) {
    return res.status(400).json({ error: "The request is not valid." });
  }

  // The user's own key. Without one that works, the answer says where to add it
  const { isSaved, key } = await readAssistantKey(res.locals.userId);

  // Stop asking when the person leaves
  const left = new AbortController();
  res.on("close", () => left.abort());

  const instructions = buildInstructions({
    userName: shortText(context?.userName, 80),
    today: shortText(context?.today, 40),
    currentPath: shortText(context?.currentPath, 300),
  });
  const keyHelp = isSaved ? REPLACE_KEY : ADD_KEY;
  const send = (event) => res.write(`${JSON.stringify(event)}\n`);

  // The answer has already started when something fails, so the error is sent as a line too
  res.type("application/x-ndjson");
  const onText = (text) => send({ type: "text", text });
  try {
    const content = key
      ? await askGemini({ key, instructions, contents, onText, signal: left.signal })
      : answerWithText(keyHelp, onText);
    send({ type: "done", content });
  } catch (error) {
    if (left.signal.aborted) return;
    console.error(`Assistant failed: ${error.name}, ${key ? error.message.replaceAll(key, "") : error.message}`);
    send({ type: "error", error: error.publicMessage ?? "The assistant is unavailable right now. Try again in a moment." });
  }
  res.end();
}
