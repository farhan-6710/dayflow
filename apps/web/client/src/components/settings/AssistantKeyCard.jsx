import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { AnimatePresence } from "framer-motion";
import { Sparkles } from "lucide-react";

import AssistantKeyForm from "@/components/settings/AssistantKeyForm";
import SettingsCard from "@/components/settings/SettingsCard";
import ConfirmationModal from "@/components/shared/ConfirmationModal";
import ErrorBanner from "@/components/shared/ErrorBanner";
import LoadingSkeleton from "@/components/shared/LoadingSkeleton";
import { Button } from "@/components/ui/button";
import { BRAND_ASSISTANT_NAME } from "@/constants/brand/brandManifest";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { deleteAssistantKey, fetchAssistantKey } from "@/services/settings/assistantKeyService";
import { showToast } from "@/utils/shared/showToast";

// The user's own Gemini API key for the assistant: a field to add one, or how the saved one ends
export default function AssistantKeyCard() {
  const queryClient = useQueryClient();
  const [isReplacing, setIsReplacing] = useState(false);
  const [confirmOpen, setConfirmOpen] = useState(false);

  // Fetch whether a key is saved, using the assistant key API
  const assistantKey = useQuery({ queryKey: QUERY_KEYS.ASSISTANT_KEY, queryFn: fetchAssistantKey });
  const lastFour = assistantKey.data?.last_four;

  // Remove the key, then show the empty field again
  const removeMutation = useMutation({
    mutationFn: async () => {
      await deleteAssistantKey();
      await queryClient.invalidateQueries({ queryKey: QUERY_KEYS.ASSISTANT_KEY });
    },
    onSuccess: () => {
      setConfirmOpen(false);
      showToast("success", "API key removed.");
    },
    onError: (error) => showToast("error", error.message),
  });

  const showsForm = isReplacing || assistantKey.data?.is_saved === false;

  return (
    <SettingsCard
      title={`${BRAND_ASSISTANT_NAME}, your assistant`}
      description={`${BRAND_ASSISTANT_NAME} answers with your own Gemini API key.`}
      icon={Sparkles}
    >
      {assistantKey.isLoadingError && (
        <ErrorBanner message="Couldn't load your API key." onRetry={() => assistantKey.refetch()} />
      )}
      {showsForm && (
        <AssistantKeyForm
          onSaved={() => setIsReplacing(false)}
          onCancel={isReplacing ? () => setIsReplacing(false) : undefined}
        />
      )}
      {!showsForm && !assistantKey.isLoadingError && (
        <LoadingSkeleton loading={assistantKey.isPending}>
          <div className="space-y-4">
            <p className="text-sm">
              {assistantKey.data && !lastFour
                ? "The saved key can't be read. Add it again."
                : `Your key is saved. It ends in ${lastFour ?? "0000"}.`}
            </p>
            <div className="flex flex-wrap gap-2">
              <Button type="button" variant="outline" size="lg" onClick={() => setIsReplacing(true)}>
                Replace
              </Button>
              <Button type="button" variant="destructive" size="lg" onClick={() => setConfirmOpen(true)}>
                Remove
              </Button>
            </div>
          </div>
        </LoadingSkeleton>
      )}
      <AnimatePresence>
        {confirmOpen && (
          <ConfirmationModal
            key="dialog"
            title="Remove your API key?"
            description={`${BRAND_ASSISTANT_NAME} can't answer until you add a key again.`}
            confirmLabel="Remove"
            loading={removeMutation.isPending}
            onConfirm={() => removeMutation.mutate()}
            onClose={() => setConfirmOpen(false)}
          />
        )}
      </AnimatePresence>
    </SettingsCard>
  );
}
