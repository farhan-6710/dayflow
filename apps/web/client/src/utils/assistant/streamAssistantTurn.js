import { askAssistant } from "@/services/assistant/assistantService";

const UNAVAILABLE = "The assistant is unavailable right now.";

/** Yields each event of the function's NDJSON stream as soon as its line is complete. */
async function* readEvents(body) {
  const reader = body.getReader();
  const decoder = new TextDecoder();
  let buffer = "";
  for (;;) {
    const { done, value } = await reader.read();
    buffer += decoder.decode(value, { stream: !done });
    const lines = buffer.split("\n");
    buffer = done ? "" : (lines.pop() ?? "");
    for (const line of lines) if (line.trim()) yield JSON.parse(line);
    if (done) return;
  }
}

// Ask the assistant for one turn. `onText` gets each piece of the answer as it arrives;
// the finished turn is returned for the history
export async function streamAssistantTurn(contents, context, onText) {
  const answer = await askAssistant({ contents, context });

  // Read to the end even after `done`, so the response closes cleanly instead of being aborted.
  let content = null;
  for await (const event of readEvents(answer)) {
    if (event.type === "text") onText(event.text);
    else if (event.type === "done") content = event.content;
    else if (event.type === "error") throw new Error(event.error || UNAVAILABLE);
  }
  if (!content) throw new Error(UNAVAILABLE);
  return content;
}
