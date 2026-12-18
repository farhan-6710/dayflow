import { useState } from "react";
import { AnimatePresence } from "framer-motion";

import ActivityChatComposer from "@/components/client-activities/ActivityChatComposer";
import ActivityChatMessages from "@/components/client-activities/ActivityChatMessages";
import DeleteActivityMessageDialog from "@/components/client-activities/DeleteActivityMessageDialog";
import ErrorBanner from "@/components/shared/ErrorBanner";
import { useActivityMessages } from "@/hooks/client-activities/useActivityMessages";

// The chat of one project, with the box to write in
export default function ActivityChatThread({ projectId, canEdit, raisedBy }) {
  const { messages, isPaused } = useActivityMessages(projectId);

  // The message being edited or deleted, null when there is none
  const [editing, setEditing] = useState(null);
  const [deleting, setDeleting] = useState(null);

  // If the messages could not be loaded, show the error message
  if (messages.isLoadingError) {
    return <ErrorBanner message="Couldn't load the chat." onRetry={() => messages.refetch()} />;
  }

  return (
    <div className="min-w-0">
      <ActivityChatMessages
        messages={messages.data}
        raisedBy={raisedBy}
        canEdit={canEdit}
        onEdit={setEditing}
        onDelete={setDeleting}
      />
      {isPaused && (
        <p role="status" className="mt-2 text-xs text-muted-foreground">
          Live updates are paused. Reconnecting…
        </p>
      )}
      {/* The key starts the box again with the text of the message being edited */}
      {canEdit && (
        <ActivityChatComposer
          key={editing?.id ?? "new"}
          projectId={projectId}
          raisedBy={raisedBy}
          editing={editing}
          onDone={() => setEditing(null)}
        />
      )}
      <AnimatePresence>
        {deleting && (
          <DeleteActivityMessageDialog
            key={deleting.id}
            message={deleting}
            onClose={() => setDeleting(null)}
            onDeleted={() => {
              if (editing?.id === deleting.id) setEditing(null);
            }}
          />
        )}
      </AnimatePresence>
    </div>
  );
}
