import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";

import ClientFormFields from "@/components/clients/ClientFormFields";
import FormDialog from "@/components/shared/FormDialog";
import { CHARCOAL } from "@/constants/shared/avatarColors";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useCloseFormDialog } from "@/hooks/unsaved-changes/useCloseFormDialog";
import { createClient, updateClient } from "@/services/clients/clientsService";
import { showToast } from "@/utils/shared/showToast";

// client: null adds a new client
export default function ClientFormDialog({ client, onClose, onDelete }) {
  const queryClient = useQueryClient();

  // The form starts from the saved client, or empty for a new one
  const savedForm = {
    companyName: client?.company_name ?? "",
    clientName: client?.client_name ?? "",
    mobileNumber: client?.mobile_number ?? "",
    email: client?.email ?? "",
    secondaryContactName: client?.secondary_contact_name ?? "",
    secondaryContactNumber: client?.secondary_contact_number ?? "",
    websiteUrl: client?.website_url ?? "",
    color: client?.color_hex ?? CHARCOAL,
    isActive: client?.is_active ?? true,
  };
  const [form, setForm] = useState(savedForm);

  // Update the client, or create a new one. The server checks the email and its message shows in the toast
  const saveMutation = useMutation({
    mutationFn: () => {
      if (!form.companyName.trim()) {
        throw new Error("Enter the company or brand name.");
      }

      const clientToSave = {
        company_name: form.companyName.trim(),
        client_name: form.clientName.trim() || null,
        mobile_number: form.mobileNumber.trim() || null,
        email: form.email.trim() || null,
        secondary_contact_name: form.secondaryContactName.trim() || null,
        secondary_contact_number: form.secondaryContactNumber.trim() || null,
        website_url: form.websiteUrl.trim() || null,
        color_hex: form.color,
        is_active: form.isActive,
      };
      return client ? updateClient(client.id, clientToSave) : createClient(clientToSave);
    },
    onSuccess: () => {
      // A new client comes with its first project
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.CLIENTS });
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.PROJECTS });
      showToast("success", client ? "Client updated." : "Client added.");
      onClose();
    },
    onError: (error) => showToast("error", error.message),
  });

  // A new email may be another person, so the database turns portal access off
  const losesAccess = client?.portal_enabled === true && form.email.trim().toLowerCase() !== client.email;

  const close = useCloseFormDialog({
    id: "client-dialog",
    hasUnsavedChanges: JSON.stringify(form) !== JSON.stringify(savedForm),
    isCreate: !client,
    onSave: saveMutation.mutateAsync,
    onClose,
  });

  const onSubmit = (event) => {
    event.preventDefault();
    saveMutation.mutate();
  };

  return (
    <FormDialog
      className="sm:max-w-xl"
      title={client ? "Edit client" : "New client"}
      description="The email is also how this client signs in to the client portal."
      submitLabel={client ? "Save changes" : "Add client"}
      saving={saveMutation.isPending}
      onClose={close}
      onSubmit={onSubmit}
      onDelete={client ? () => onDelete(client) : undefined}
    >
      <ClientFormFields
        form={form}
        onChange={setForm}
        disabled={saveMutation.isPending}
        isNew={!client}
        losesAccess={losesAccess}
      />
    </FormDialog>
  );
}
