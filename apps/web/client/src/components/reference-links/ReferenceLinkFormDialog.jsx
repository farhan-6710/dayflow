import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";

import FormDialog from "@/components/shared/FormDialog";
import TextField from "@/components/shared/TextField";
import { useCloseFormDialog } from "@/hooks/unsaved-changes/useCloseFormDialog";
import { safeExternalHref } from "@/utils/shared/safeExternalHref";
import { showToast } from "@/utils/shared/showToast";

// link: null adds a new link
export default function ReferenceLinkFormDialog({
  link,
  ownerLabel,
  queryKey,
  createLink,
  updateLink,
  onClose,
  onDelete,
}) {
  const queryClient = useQueryClient();

  // The form starts from the saved link, or empty for a new one
  const savedForm = {
    label: link?.label ?? "",
    url: link?.url ?? "",
  };
  const [form, setForm] = useState(savedForm);

  // Check the form. Update the link, or create a new one, then refresh the list and close the dialog
  const saveMutation = useMutation({
    mutationFn: () => {
      if (!safeExternalHref(form.url)) {
        throw new Error("Enter a valid web address.");
      }

      const linkToSave = { url: form.url.trim(), label: form.label.trim() || null };
      return link ? updateLink(link.id, linkToSave) : createLink(linkToSave);
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey });
      showToast("success", link ? "Link updated." : "Link added.");
      onClose();
    },
    onError: (error) => showToast("error", error.message),
  });

  const close = useCloseFormDialog({
    id: "reference-link-dialog",
    hasUnsavedChanges: JSON.stringify(form) !== JSON.stringify(savedForm),
    isCreate: !link,
    onSave: saveMutation.mutateAsync,
    onClose,
  });

  const onSubmit = (event) => {
    event.preventDefault();
    saveMutation.mutate();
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
