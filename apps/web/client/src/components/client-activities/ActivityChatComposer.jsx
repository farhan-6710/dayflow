import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { Loader2, Send } from "lucide-react";

import { Button } from "@/components/ui/button";
import { Textarea } from "@/components/ui/textarea";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useRegisterUnsavedChanges } from "@/hooks/unsaved-changes/useRegisterUnsavedChanges";
import { createActivityMessage } from "@/services/client-activities/activityMessagesService";
import { mergeMessages } from "@/utils/client-activities/mergeMessages";
import { showToast } from "@/utils/shared/showToast";

const MAX_LENGTH = 4000;

export default function ActivityChatComposer({ projectId, raisedBy }) {
  const queryClient = useQueryClient();
  const [draft, setDraft] = useState("");

  // Check the message and send it. It shows here at once, also when the live connection is down
  const sendMutation = useMutation({
    mutationFn: () => {
      const body = draft.trim();
      if (!body) {
        throw new Error("Write a message first.");
      }
      return createActivityMessage({ project_id: projectId, raised_by: raisedBy, body });
    },
    onSuccess: (message) => {
      queryClient.setQueryData(QUERY_KEYS.ACTIVITY_MESSAGES(projectId), (current) =>
        mergeMessages(current ?? [], [message]),
      );
      setDraft("");
    },
    onError: (error) => showToast("error", error.message),
  });

  useRegisterUnsavedChanges({
    id: "activity-chat-composer",
    isDirty: draft.trim() !== "",
    onSave: sendMutation.mutateAsync,
  });

  const onSubmit = (event) => {
    event.preventDefault();
    if (!sendMutation.isPending) sendMutation.mutate();
  };

  // Enter sends, Shift+Enter adds a line. While typing Japanese or Chinese, Enter picks a word
  const sendOnEnter = (event) => {
    if (event.key === "Enter" && !event.shiftKey && !event.nativeEvent.isComposing) onSubmit(event);
  };

  // Read-only while sending, so the cursor stays in the box
  return (
    <form onSubmit={onSubmit} className="mt-3 flex items-end gap-2">
      <Textarea
        value={draft}
        onChange={(event) => setDraft(event.target.value)}
        onKeyDown={sendOnEnter}
        readOnly={sendMutation.isPending}
        maxLength={MAX_LENGTH}
        rows={1}
        placeholder="Write a message"
        aria-label="New message"
        className="max-h-32 min-h-10 resize-none bg-background"
      />
      <Button type="submit" size="icon-lg" aria-label="Send" disabled={sendMutation.isPending}>
        {sendMutation.isPending ? (
          <Loader2 className="animate-spin" aria-hidden="true" />
        ) : (
          <Send aria-hidden="true" />
        )}
      </Button>
    </form>
  );
}
