import { useEffect, useRef, useState } from "react";
import { useLocation } from "react-router";

import { loadChat, saveChat, trimHistory } from "@/utils/assistant/assistantSession";
import { answerToolCalls } from "@/utils/assistant/assistantTools";
import { streamAssistantTurn } from "@/utils/assistant/streamAssistantTurn";
import { useAuth } from "@/hooks/auth/useAuth";

/** Tool round trips allowed for one question before giving up. */
const MAX_STEPS = 6;

const NO_ANSWER = "I couldn't find an answer to that. Try asking another way.";

// The chat with the reply so far: a new bubble at first, then the same one with more text
function withReply(messages, id, text) {
  const isShown = messages.some((message) => message.id === id);
  if (!isShown) return [...messages, { id, role: "assistant", text }];
  return messages.map((message) => (message.id === id ? { ...message, text } : message));
}

/**
 * Chat state and the tool loop: stream a turn from the function, show its text as it arrives, run
 * any tool calls here, repeat until the model answers. One question gets one assistant bubble.
 */
export function useAssistant() {
  const { user, profile } = useAuth();
  const { pathname } = useLocation();
  const [messages, setMessages] = useState([]);
  // idle: waiting for a question. thinking: waiting on the model or a tool. streaming: text is arriving
  const [status, setStatus] = useState("idle");
  const [streamingId, setStreamingId] = useState(null);
  const [error, setError] = useState(null);
  const history = useRef([]);
  const displayName = profile?.display_name ?? "";
  const userId = user?.id ?? null;
  const restoredFor = useRef(null);

  // Restore this tab's chat after a refresh, once per signed-in user.
  useEffect(() => {
    if (!userId || restoredFor.current === userId) return;
    restoredFor.current = userId;
    const saved = loadChat(userId);
    history.current = saved.history;
    setMessages(saved.messages);
  }, [userId]);

  // Save once a turn has finished, never mid-stream.
  useEffect(() => {
    if (!userId || status !== "idle" || restoredFor.current !== userId) return;
    saveChat(userId, { messages, history: history.current });
  }, [userId, messages, status]);

  async function ask(question) {
    const trimmed = question.trim();
    if (!trimmed || status !== "idle" || !user) return;
    setError(null);
    setStatus("thinking");
    setMessages((current) => [...current, { id: crypto.randomUUID(), role: "user", text: trimmed }]);

    const context = { userName: displayName, today: new Date().toDateString(), currentPath: pathname };
    let contents = trimHistory([...history.current, { role: "user", parts: [{ text: trimmed }] }]);
    const replyId = crypto.randomUUID();
    let shown = "";
    let startsParagraph = false;

    function showText(piece) {
      const text = startsParagraph && shown ? `${shown}\n\n${piece}` : shown + piece;
      shown = text;
      startsParagraph = false;
      setMessages((current) => withReply(current, replyId, text));
      setStreamingId(replyId);
      setStatus("streaming");
    }

    try {
      for (let step = 0; step < MAX_STEPS; step += 1) {
        const reply = await streamAssistantTurn(contents, context, showText);
        contents = [...contents, reply];
        const calls = reply.parts.filter((part) => part.functionCall);
        if (!calls.length) {
          history.current = contents;
          if (!shown) showText(NO_ANSWER);
          return;
        }
        // Text after a tool call starts a new paragraph
        startsParagraph = true;
        setStatus("thinking");
        contents = [...contents, await answerToolCalls(calls)];
      }
      setError("That took too many steps. Try a more specific question.");
    } catch (caught) {
      setError((caught instanceof Error && caught.message) || "The assistant is unavailable right now.");
    } finally {
      setStatus("idle");
      setStreamingId(null);
    }
  }

  function reset() {
    history.current = [];
    setMessages([]);
    setError(null);
  }

  return { messages, status, streamingId, error, ask, reset, displayName };
}
