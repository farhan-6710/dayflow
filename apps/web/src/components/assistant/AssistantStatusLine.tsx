import { SheetDescription } from "@/components/ui/sheet";
import type { AssistantStatus } from "@/hooks/assistant/useAssistant";

const STATUS_LABEL: Record<AssistantStatus, string> = { idle: "Online", thinking: "Thinking…", streaming: "Typing…" };

/** Live status under the name: a pulsing dot, and what the assistant is doing right now. */
export default function AssistantStatusLine({ status }: { status: AssistantStatus }) {
  return (
    <SheetDescription className="mt-0.5 flex items-center gap-2 text-xs">
      <span className="relative flex size-2" aria-hidden="true">
        <span className="absolute inline-flex size-full animate-ping rounded-full bg-success opacity-60" />
        <span className="relative inline-flex size-2 rounded-full bg-success" />
      </span>
      <span aria-live="polite">{STATUS_LABEL[status]}</span>
    </SheetDescription>
  );
}
