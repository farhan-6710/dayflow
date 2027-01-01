import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";

import SubmitButton from "@/components/shared/SubmitButton";
import { Button } from "@/components/ui/button";
import { Textarea } from "@/components/ui/textarea";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useWarnBeforeLeaving } from "@/hooks/unsaved-changes/useWarnBeforeLeaving";
import { createClientMessage, updateClientMessage } from "@/services/clients/clientMessagesService";
import { showToast } from "@/utils/shared/showToast";

// editing: null writes a new note
// onDone: called after saving or cancelling an edit
export default function ClientChatComposer({ clientId, editing, onDone }) {
  const queryClient = useQueryClient();
  const [draft, setDraft] = useState(editing?.body ?? "");

  // Check the note. Save it as a new one or over the edited one, then refresh the list
  const sendMutation = useMutation({
    mutationFn: () => {
      const body = draft.trim();
      if (!body) {
        throw new Error("Write a note first.");
      }

      return editing
        ? updateClientMessage(editing.id, { body })
        : createClientMessage({ client_id: clientId, body });
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.CLIENT_MESSAGES(clientId) });
      showToast("success", editing ? "Note updated." : "Note saved.");
      setDraft("");
      onDone();
    },
    onError: (error) => showToast("error", error.message),
  });

  useWarnBeforeLeaving({
    id: "client-chat-composer",
    hasUnsavedChanges: draft.trim() !== "" && draft !== editing?.body,
    onSave: sendMutation.mutateAsync,
  });

  const onSubmit = (event) => {
    event.preventDefault();
    sendMutation.mutate();
  };

  const sendOnEnter = (event) => {
    if (event.key === "Enter" && !event.shiftKey && !event.nativeEvent.isComposing) onSubmit(event);
  };

  return (
    <form onSubmit={onSubmit} className="mt-4 space-y-2">
      <Textarea
        value={draft}
        onChange={(event) => setDraft(event.target.value)}
        onKeyDown={sendOnEnter}
        disabled={sendMutation.isPending}
        placeholder={editing ? "Edit your note" : "Write a note only you can see. Enter saves, Shift+Enter adds a line."}
        aria-label={editing ? "Edit note" : "New note"}
        className="min-h-20 bg-background"
      />
      <div className="flex justify-end gap-2">
        {editing && (
          <Button type="button" variant="ghost" size="lg" disabled={sendMutation.isPending} onClick={onDone}>
            Cancel
          </Button>
        )}
        <SubmitButton loading={sendMutation.isPending}>
          Save
        </SubmitButton>
      </div>
    </form>
  );
}
