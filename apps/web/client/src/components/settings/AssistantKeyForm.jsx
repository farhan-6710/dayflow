import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";

import PasswordField from "@/components/shared/PasswordField";
import SubmitButton from "@/components/shared/SubmitButton";
import { Button } from "@/components/ui/button";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useWarnBeforeLeaving } from "@/hooks/unsaved-changes/useWarnBeforeLeaving";
import { updateAssistantKey } from "@/services/settings/assistantKeyService";
import { showToast } from "@/utils/shared/showToast";

// Where Google makes Gemini API keys
const GEMINI_KEYS_URL = "https://aistudio.google.com/apikey";

// Takes a Gemini API key. A saved one never comes back, so the field always starts empty
// onCancel: adds a Cancel button, for when a key is already saved
export default function AssistantKeyForm({ onSaved, onCancel }) {
  const queryClient = useQueryClient();
  const [key, setKey] = useState("");

  // Save the key, then load its last characters
  const saveMutation = useMutation({
    mutationFn: async () => {
      await updateAssistantKey(key.trim());
      setKey("");
      await queryClient.invalidateQueries({ queryKey: QUERY_KEYS.ASSISTANT_KEY });
    },
    onSuccess: () => {
      showToast("success", "API key saved.");
      onSaved();
    },
    onError: (error) => showToast("error", error.message),
  });

  useWarnBeforeLeaving({
    id: "settings-assistant-key",
    hasUnsavedChanges: key !== "",
    onSave: saveMutation.mutateAsync,
  });

  const onSubmit = (event) => {
    event.preventDefault();
    saveMutation.mutate();
  };

  return (
    <form onSubmit={onSubmit} className="space-y-4">
      <PasswordField
        id="settings-assistant-key"
        label="Gemini API key"
        autoComplete="off"
        placeholder="Paste your key"
        hint="Stored encrypted, and never shown again."
        value={key}
        onChange={setKey}
        disabled={saveMutation.isPending}
      />
      <p className="text-sm text-pretty text-muted-foreground">
        No key yet?{" "}
        <a
          href={GEMINI_KEYS_URL}
          target="_blank"
          rel="noopener noreferrer"
          className="text-brand-text underline underline-offset-4"
        >
          Get one in Google AI Studio
        </a>
      </p>
      <div className="flex flex-wrap gap-2">
        <SubmitButton variant="outline" loading={saveMutation.isPending} disabled={!key.trim()}>
          Save key
        </SubmitButton>
        {onCancel && (
          <Button type="button" variant="ghost" size="lg" disabled={saveMutation.isPending} onClick={onCancel}>
            Cancel
          </Button>
        )}
      </div>
    </form>
  );
}
