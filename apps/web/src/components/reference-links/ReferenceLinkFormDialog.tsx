import { useState, type FormEvent } from "react";
import { useMutation, useQueryClient, type QueryKey } from "@tanstack/react-query";

import FormDialog from "@/components/shared/FormDialog";
import TextField from "@/components/shared/TextField";
import { useUnsavedDialog } from "@/hooks/unsaved-changes/useUnsavedDialog";
import type { ReferenceLink, ReferenceLinkInput } from "@/types/reference-links/referenceLink";
import { safeExternalHref } from "@/utils/shared/safeExternalHref";
import { showToast } from "@/utils/shared/showToast";

type ReferenceLinkFormDialogProps = {
  /** Null adds a new link */
  link: ReferenceLink | null;
  ownerLabel: string;
  queryKey: QueryKey;
  createLink: (input: ReferenceLinkInput) => Promise<ReferenceLink>;
  updateLink: (linkId: string, input: ReferenceLinkInput) => Promise<ReferenceLink>;
  onClose: () => void;
  onDelete: (link: ReferenceLink) => void;
};

export default function ReferenceLinkFormDialog({
  link,
  ownerLabel,
  queryKey,
  createLink,
  updateLink,
  onClose,
  onDelete,
}: ReferenceLinkFormDialogProps) {
  const queryClient = useQueryClient();

  // The form starts from the saved link, or empty for a new one
  const savedForm = {
    label: link?.label ?? "",
    url: link?.url ?? "",
  };
  const [form, setForm] = useState(savedForm);

  // Update the link, or create a new one, then refresh the list and close the dialog
  const saveMutation = useMutation({
    mutationFn: () => {
      const input = { url: form.url.trim(), label: form.label.trim() || null };
      return link ? updateLink(link.id, input) : createLink(input);
    },
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey });
      showToast("success", link ? "Link updated." : "Link added.");
      onClose();
    },
    onError: () => showToast("error", "Couldn't save the link. Please try again."),
  });

  // Check the form, then save. Throws on failure, so the unsaved changes question stays open
  const save = async () => {
    if (!safeExternalHref(form.url)) {
      showToast("error", "Enter a valid web address.");
      throw new Error("The web address is not valid.");
    }
    await saveMutation.mutateAsync();
  };

  const close = useUnsavedDialog({
    id: "reference-link-dialog",
    isDirty: JSON.stringify(form) !== JSON.stringify(savedForm),
    isCreate: !link,
    onSave: save,
    onClose,
  });

  // The user has already seen the error as a toast
  const onSubmit = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    save().catch(() => undefined);
  };

  return (
    <FormDialog
      className="sm:max-w-md"
      title={link ? "Edit link" : "Add link"}
      description={`Keep a doc, ticket or article with this ${ownerLabel}.`}
      submitLabel={link ? "Save link" : "Add link"}
      saving={saveMutation.isPending}
      onClose={close}
      onSubmit={onSubmit}
      onDelete={link ? () => onDelete(link) : undefined}
    >
      <TextField
        id="reference-link-label"
        label="Name (optional)"
        placeholder="e.g. Proposal PDF"
        value={form.label}
        onChange={(label) => setForm({ ...form, label })}
        disabled={saveMutation.isPending}
      />
      <TextField
        id="reference-link-url"
        label="Web address"
        inputMode="url"
        placeholder="https://"
        value={form.url}
        onChange={(url) => setForm({ ...form, url })}
        disabled={saveMutation.isPending}
        required
      />
    </FormDialog>
  );
}
