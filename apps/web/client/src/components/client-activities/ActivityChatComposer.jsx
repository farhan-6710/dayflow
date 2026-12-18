import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { Check, Loader2, Send, X } from "lucide-react";

import { Button } from "@/components/ui/button";
import { Textarea } from "@/components/ui/textarea";
import { useRegisterUnsavedChanges } from "@/hooks/unsaved-changes/useRegisterUnsavedChanges";
import { createActivityMessage, updateActivityMessage } from "@/services/client-activities/activityMessagesService";
import { showMessage } from "@/utils/client-activities/chatCache";
import { showToast } from "@/utils/shared/showToast";

const MAX_LENGTH = 4000;

// editing: the message to change, or null to write a new one
// onDone: called after saving or cancelling a change
export default function ActivityChatComposer({ projectId, raisedBy, editing, onDone }) {
  const queryClient = useQueryClient();
  const [draft, setDraft] = useState(editing?.body ?? "");

  // Check the message. Send it, or save the change. It shows here at once, also when the live connection is down
  const sendMutation = useMutation({
    mutationFn: () => {
      const body = draft.trim();
      if (!body) {
        throw new Error("Write a message first.");
      }
      return editing
        ? updateActivityMessage(editing.id, { body })
        : createActivityMessage({ project_id: projectId, raised_by: raisedBy, body });
    },
    onSuccess: (message) => {
      showMessage(queryClient, message);
      setDraft("");
      onDone();
    },
    onError: (error) => showToast("error", error.message),
  });

  useRegisterUnsavedChanges({
    id: "activity-chat-composer",
    isDirty: draft.trim() !== "" && draft !== editing?.body,
    onSave: sendMutation.mutateAsync,
  });

  const onSubmit = (event) => {
    event.preventDefault();
    if (!sendMutation.isPending) sendMutation.mutate();
  };

  // Enter sends, Shift+Enter adds a line, Escape stops a change. While typing Japanese or Chinese, Enter picks a word
  const onKeyDown = (event) => {
    if (event.key === "Enter" && !event.shiftKey && !event.nativeEvent.isComposing) onSubmit(event);
    if (event.key === "Escape" && editing) onDone();
  };

  let icon = <Send aria-hidden="true" />;
  if (editing) icon = <Check aria-hidden="true" />;
  if (sendMutation.isPending) icon = <Loader2 className="animate-spin" aria-hidden="true" />;

  // Read-only while sending, so the cursor stays in the box
  return (
    <form onSubmit={onSubmit} className="mt-3 flex items-end gap-2">
      <Textarea
        value={draft}
        onChange={(event) => setDraft(event.target.value)}
        onKeyDown={onKeyDown}
        readOnly={sendMutation.isPending}
        maxLength={MAX_LENGTH}
        rows={1}
        autoFocus={Boolean(editing)}
        placeholder="Write a message"
        aria-label={editing ? "Edit message" : "New message"}
        className="max-h-32 min-h-10 resize-none bg-background"
      />
      {editing && (
        <Button type="button" variant="ghost" size="icon-lg" aria-label="Cancel" onClick={onDone}>
          <X aria-hidden="true" />
        </Button>
      )}
      <Button type="submit" size="icon-lg" aria-label={editing ? "Save" : "Send"} disabled={sendMutation.isPending}>
        {icon}
      </Button>
    </form>
  );
}
