import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";

import SubmitButton from "@/components/shared/SubmitButton";
import { Button } from "@/components/ui/button";
import { Textarea } from "@/components/ui/textarea";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useWarnBeforeLeaving } from "@/hooks/unsaved-changes/useWarnBeforeLeaving";
import { createClientMessage, updateClientMessage } from "@/services/clients/clientMessagesService";
import { showToast } from "@/utils/shared/showToast";

// The form under the private notes, for a new note or an edit
// editing: null writes a new note
// onDone: called after saving or cancelling an edit
export default function ClientPrivateNoteForm({ clientId, editing, onDone }) {
  const queryClient = useQueryClient();
  const [draft, setDraft] = useState(editing?.body ?? "");

  // Check the note. Save it as a new one or over the edited one, then refresh the list
  const saveMutation = useMutation({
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
    id: "client-private-note-form",
    hasUnsavedChanges: draft.trim() !== "" && draft !== editing?.body,
    onSave: saveMutation.mutateAsync,
  });

  const onSubmit = (event) => {
    event.preventDefault();
    saveMutation.mutate();
  };

  const saveOnEnter = (event) => {
    if (event.key === "Enter" && !event.shiftKey && !event.nativeEvent.isComposing) onSubmit(event);
  };

  return (
    <form onSubmit={onSubmit} className="mt-4 space-y-2">
      <Textarea
        value={draft}
        onChange={(event) => setDraft(event.target.value)}
        onKeyDown={saveOnEnter}
        disabled={saveMutation.isPending}
        placeholder={editing ? "Edit your note" : "Write a note only you can see. Enter saves, Shift+Enter adds a line."}
        aria-label={editing ? "Edit note" : "New note"}
        className="min-h-20 bg-background"
      />
      <div className="flex justify-end gap-2">
        {editing && (
          <Button type="button" variant="ghost" size="lg" disabled={saveMutation.isPending} onClick={onDone}>
            Cancel
          </Button>
        )}
        <SubmitButton loading={saveMutation.isPending}>
          Save
        </SubmitButton>
      </div>
    </form>
  );
}
