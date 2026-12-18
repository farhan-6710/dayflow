import { Loader2 } from "lucide-react";

import ActivityChatComposer from "@/components/client-activities/ActivityChatComposer";
import ActivityChatMessage from "@/components/client-activities/ActivityChatMessage";
import ErrorBanner from "@/components/shared/ErrorBanner";
import { useActivityMessages } from "@/hooks/client-activities/useActivityMessages";

// The messages of one project, with the box to write a new one
export default function ActivityChatThread({ projectId, canEdit, raisedBy }) {
  const { messages, isPaused } = useActivityMessages(projectId);
  const otherPerson = raisedBy === "client" ? "freelancer" : "client";

  // If the messages could not be loaded, show the error message
  if (messages.isLoadingError) {
    return <ErrorBanner message="Couldn't load the chat." onRetry={() => messages.refetch()} />;
  }

  return (
    <div className="min-w-0">
      {/* Reversed, so the list starts at the newest message and stays there when one arrives */}
      <div
        role="log"
        aria-label="Messages"
        tabIndex={0}
        className="flex h-96 flex-col-reverse overflow-y-auto rounded-lg outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50"
      >
        {messages.isPending && (
          <div className="m-auto">
            <Loader2 className="size-5 animate-spin text-muted-foreground" aria-hidden="true" />
            <span className="sr-only">Loading the chat</span>
          </div>
        )}
        {messages.data?.length === 0 && (
          <p className="m-auto max-w-xs text-center text-sm text-muted-foreground text-pretty">
            No messages yet. What you write here goes straight to your {otherPerson}.
          </p>
        )}
        {messages.data?.length > 0 && (
          <ul className="mb-auto flex flex-col gap-2 p-1">
            {messages.data.map((message) => (
              <ActivityChatMessage key={message.id} message={message} isMine={message.raised_by === raisedBy} />
            ))}
          </ul>
        )}
      </div>
      {isPaused && (
        <p role="status" className="mt-2 text-xs text-muted-foreground">
          Live updates are paused. Reconnecting…
        </p>
      )}
      {canEdit && <ActivityChatComposer projectId={projectId} raisedBy={raisedBy} />}
    </div>
  );
}
