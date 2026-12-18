import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { Send } from "lucide-react";

import SubmitButton from "@/components/shared/SubmitButton";
import { Button } from "@/components/ui/button";
import { Textarea } from "@/components/ui/textarea";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useRegisterUnsavedChanges } from "@/hooks/unsaved-changes/useRegisterUnsavedChanges";
import { createClientMessage, updateClientMessage } from "@/services/clients/clientMessagesService";
import { showToast } from "@/utils/shared/showToast";

// editing: null writes a new message
// onDone: called after saving or cancelling an edit
export default function ClientChatComposer({ clientId, editing, onDone }) {
  const queryClient = useQueryClient();
  const [draft, setDraft] = useState(editing?.body ?? "");

  // Check the message. Send it, or save the edited one, then refresh the conversation
  const sendMutation = useMutation({
    mutationFn: () => {
      const body = draft.trim();
      if (!body) {
        throw new Error("Write a message first.");
      }

      return editing
        ? updateClientMessage(editing.id, { body })
        : createClientMessage({ client_id: clientId, body });
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.CLIENT_MESSAGES(clientId) });
      showToast("success", editing ? "Message updated." : "Message sent.");
      setDraft("");
      onDone();
    },
    onError: (error) => showToast("error", error.message),
  });

  useRegisterUnsavedChanges({
    id: "client-chat-composer",
    isDirty: draft.trim() !== "" && draft !== editing?.body,
    onSave: sendMutation.mutateAsync,
  });

  const onSubmit = (event) => {
    event.preventDefault();
    sendMutation.mutate();
  };

  const sendOnEnter = (event) => {
    if (event.key === "Enter" && !event.shiftKey) onSubmit(event);
  };

  return (
    <form onSubmit={onSubmit} className="mt-4 space-y-2">
      <Textarea
        value={draft}
        onChange={(event) => setDraft(event.target.value)}
        onKeyDown={sendOnEnter}
        disabled={sendMutation.isPending}
        placeholder={editing ? "Edit your message" : "Write a message. Enter sends, Shift+Enter adds a line."}
        aria-label={editing ? "Edit message" : "New message"}
        className="min-h-20 bg-background"
      />
      <div className="flex justify-end gap-2">
        {editing && (
          <Button type="button" variant="ghost" size="lg" disabled={sendMutation.isPending} onClick={onDone}>
            Cancel
          </Button>
        )}
        <SubmitButton loading={sendMutation.isPending}>
          {!sendMutation.isPending && <Send aria-hidden="true" />}
          {editing ? "Save" : "Send"}
        </SubmitButton>
      </div>
    </form>
  );
}
