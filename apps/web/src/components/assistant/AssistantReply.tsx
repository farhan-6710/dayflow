import AssistantAvatar from "@/components/assistant/AssistantAvatar";
import AssistantRichText from "@/components/assistant/AssistantRichText";
import { ASSISTANT_BUBBLE_CLASS } from "@/constants/assistant/assistantSuggestions";
import { useTypewriter } from "@/hooks/assistant/useTypewriter";
import type { AssistantMessage } from "@/types/assistant/assistant";

type AssistantReplyProps = {
  message: AssistantMessage;
  /** True while this reply is the one streaming in. */
  live: boolean;
  onNavigate: () => void;
};

/** One answer bubble. A reply that starts streaming while on screen types itself out. */
export default function AssistantReply({ message, live, onNavigate }: AssistantReplyProps) {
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
