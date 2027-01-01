import { useEffect, useRef } from "react";

import AssistantLogo from "@/components/assistant/AssistantLogo";
import AssistantRichText from "@/components/assistant/AssistantRichText";
import { ASSISTANT_BUBBLE_CLASS, ASSISTANT_NAME } from "@/constants/assistant/assistantSuggestions";
import { useTypewriter } from "@/hooks/assistant/useTypewriter";

/** How close to the bottom (px) the list must be for typing to keep scrolling it. */
const FOLLOW_DISTANCE_PX = 160;

// Flowy's picture beside its messages
function AssistantAvatar() {
  return (
    <span className="grid size-8 shrink-0 place-items-center rounded-full border border-border bg-card text-chart-1 shadow-xs">
      <AssistantLogo className="size-4.5" />
    </span>
  );
}

/** One answer bubble. A reply that starts streaming while on screen types itself out. */
// live: true while this reply is the one streaming in.
function AssistantReply({ message, live, onNavigate }) {
  const { text, isTyping } = useTypewriter(message.text, live);
  return (
    <div className="flex animate-message-in items-end gap-2">
      <AssistantAvatar />
      <div className={`${ASSISTANT_BUBBLE_CLASS} min-w-0 rounded-bl-md border border-border bg-card`}>
        <AssistantRichText text={text} onNavigate={onNavigate} streaming={live || isTyping} />
      </div>
    </div>
  );
}

// The moving dots while Flowy thinks
function AssistantTypingBubble() {
  return (
    <div className="flex animate-message-in items-end gap-2" role="status" aria-label={`${ASSISTANT_NAME} is thinking`}>
      <AssistantAvatar />
      <span className="flex h-10 items-center gap-1 rounded-2xl rounded-bl-md border border-border bg-card px-4 shadow-xs">
        {[0, 1, 2].map((dot) => (
          <span key={dot} className="size-1.5 animate-bounce rounded-full bg-chart-1/60" style={{ animationDelay: `${dot * 140}ms` }} />
        ))}
      </span>
    </div>
  );
}

/** The conversation as chat bubbles: the user's on the right, Flowy's on the left, filling in live. */
export default function AssistantMessages({ messages, status, streamingId, error, onNavigate }) {
  const listRef = useRef(null);
  const endRef = useRef(null);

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
            <p className={`${ASSISTANT_BUBBLE_CLASS} rounded-br-md bg-brand whitespace-pre-wrap text-brand-foreground`}>{message.text}</p>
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
