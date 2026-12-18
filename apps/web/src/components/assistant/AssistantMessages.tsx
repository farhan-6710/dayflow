import { useEffect, useRef } from "react";

import AssistantReply from "@/components/assistant/AssistantReply";
import AssistantTypingBubble from "@/components/assistant/AssistantTypingBubble";
import { ASSISTANT_BUBBLE_CLASS } from "@/constants/assistant/assistantSuggestions";
import type { AssistantStatus } from "@/hooks/assistant/useAssistant";
import type { AssistantMessage } from "@/types/assistant/assistant";

type AssistantMessagesProps = {
  messages: AssistantMessage[];
  status: AssistantStatus;
  streamingId: string | null;
  error: string | null;
  onNavigate: () => void;
};

/** How close to the bottom (px) the list must be for typing to keep scrolling it. */
const FOLLOW_DISTANCE_PX = 160;

/** The conversation as chat bubbles: the user's on the right, Flowy's on the left, filling in live. */
export default function AssistantMessages({ messages, status, streamingId, error, onNavigate }: AssistantMessagesProps) {
  const listRef = useRef<HTMLDivElement>(null);
  const endRef = useRef<HTMLDivElement>(null);

  // A new bubble scrolls smoothly into view.
  useEffect(() => {
    endRef.current?.scrollIntoView({ behavior: "smooth", block: "end" });
  }, [messages.length, status, error]);

  // While text types out, keep the newest line in view unless the user has scrolled up to read.
  useEffect(() => {
    const list = listRef.current;
    const scroller = list?.parentElement;
    if (!list || !scroller) return;
    const observer = new ResizeObserver(() => {
      const distanceFromEnd = scroller.scrollHeight - scroller.scrollTop - scroller.clientHeight;
      if (distanceFromEnd < FOLLOW_DISTANCE_PX) endRef.current?.scrollIntoView({ block: "end" });
    });
    observer.observe(list);
    return () => observer.disconnect();
  }, []);

  return (
    <div ref={listRef} className="flex-1 space-y-4 px-4 py-5">
      {messages.map((message) =>
        message.role === "user" ? (
          <div key={message.id} className="flex animate-message-in justify-end">
            <p className={`${ASSISTANT_BUBBLE_CLASS} rounded-br-md bg-primary whitespace-pre-wrap text-primary-foreground`}>{message.text}</p>
          </div>
        ) : (
          <AssistantReply key={message.id} message={message} live={message.id === streamingId} onNavigate={onNavigate} />
        ),
      )}
      {status === "thinking" && <AssistantTypingBubble />}
      {error && (
        <p role="alert" className="animate-message-in rounded-xl border border-destructive/30 bg-destructive/5 px-3.5 py-2.5 text-sm text-destructive">
          {error}
        </p>
      )}
      <div ref={endRef} />
    </div>
  );
}
