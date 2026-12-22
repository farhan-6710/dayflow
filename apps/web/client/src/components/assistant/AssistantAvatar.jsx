import AssistantLogo from "@/components/assistant/AssistantLogo";

// Flowy's picture beside its messages
export default function AssistantAvatar() {
  return (
    <span className="grid size-8 shrink-0 place-items-center rounded-full border border-border bg-card text-chart-1 shadow-xs">
      <AssistantLogo className="size-4.5" />
    </span>
  );
}
