import AssistantAvatar from "@/components/assistant/AssistantAvatar";
import AssistantRichText from "@/components/assistant/AssistantRichText";
import { ASSISTANT_BUBBLE_CLASS } from "@/constants/assistant/assistantSuggestions";
import { useTypewriter } from "@/hooks/assistant/useTypewriter";

/** One answer bubble. A reply that starts streaming while on screen types itself out. */
// live: true while this reply is the one streaming in.
export default function AssistantReply({ message, live, onNavigate }) {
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
