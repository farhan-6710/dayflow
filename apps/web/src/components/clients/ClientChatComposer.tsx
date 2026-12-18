import { useState, type FormEvent, type KeyboardEvent } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { Send } from "lucide-react";

import SubmitButton from "@/components/shared/SubmitButton";
import { Button } from "@/components/ui/button";
import { Textarea } from "@/components/ui/textarea";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { useRegisterUnsavedChanges } from "@/hooks/unsaved-changes/useRegisterUnsavedChanges";
import {
  createWorkspaceClientChatMessage,
  updateWorkspaceClientChatMessage,
} from "@/services/clients/clientChatMessagesService";
import type { ClientChatMessage } from "@/types/clients/clientChatMessage";
import { showToast } from "@/utils/shared/showToast";

type ClientChatComposerProps = {
  clientId: string;
  /** Null writes a new message */
  editing: ClientChatMessage | null;
  /** Called after saving or cancelling an edit */
  onDone: () => void;
};

export default function ClientChatComposer({ clientId, editing, onDone }: ClientChatComposerProps) {
  const { user } = useAuth();
  const queryClient = useQueryClient();
  const [draft, setDraft] = useState(editing?.body ?? "");

  // Send the message, or save the edited one, then refresh the conversation
  const sendMutation = useMutation({
    mutationFn: (body: string) =>
      editing
        ? updateWorkspaceClientChatMessage(editing.id, body)
        : createWorkspaceClientChatMessage(clientId, user?.id ?? "", body),
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.CLIENT_MESSAGES(clientId) });
      showToast("success", editing ? "Message updated." : "Message sent.");
      setDraft("");
      onDone();
    },
    onError: () => showToast("error", "Couldn't send that message. Please try again."),
  });

  // Check the message, then send it. Throws on failure, so the unsaved changes question stays open
  const send = async () => {
    const body = draft.trim();
    if (!body) {
      showToast("error", "Write a message first.");
      return;
    }
    await sendMutation.mutateAsync(body);
  };

  useRegisterUnsavedChanges({
    id: "client-chat-composer",
    isDirty: draft.trim() !== "" && draft !== editing?.body,
    onSave: send,
  });

  // The user has already seen the error as a toast
  const onSubmit = (event: FormEvent) => {
    event.preventDefault();
    send().catch(() => undefined);
  };

  const sendOnEnter = (event: KeyboardEvent<HTMLTextAreaElement>) => {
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
