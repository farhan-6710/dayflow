import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";

import ClientFormFields from "@/components/clients/ClientFormFields";
import FormDialog from "@/components/shared/FormDialog";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useUnsavedDialog } from "@/hooks/unsaved-changes/useUnsavedDialog";
import { createClient, updateClient } from "@/services/clients/clientsService";
import { showToast } from "@/utils/shared/showToast";

const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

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
    isActive: client?.is_active ?? true,
  };
  const [form, setForm] = useState(savedForm);

  // Check the form. Update the client, or create a new one, then refresh the clients and close the dialog
  const saveMutation = useMutation({
    mutationFn: () => {
      if (!form.companyName.trim()) {
        throw new Error("Enter the company or brand name.");
      }
      if (form.email.trim() && !EMAIL_PATTERN.test(form.email.trim())) {
        throw new Error("Enter a valid email address.");
      }

      const payload = {
        company_name: form.companyName.trim(),
        client_name: form.clientName.trim() || null,
        mobile_number: form.mobileNumber.trim() || null,
        email: form.email.trim() || null,
        secondary_contact_name: form.secondaryContactName.trim() || null,
        secondary_contact_number: form.secondaryContactNumber.trim() || null,
        website_url: form.websiteUrl.trim() || null,
        is_active: form.isActive,
      };
      return client ? updateClient(client.id, payload) : createClient(payload);
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.CLIENTS });
      showToast("success", client ? "Client updated." : "Client added.");
      onClose();
    },
    onError: (error) => showToast("error", error.message),
  });

  // A new email may be another person, so the database turns portal access off
  const losesAccess = client?.portal_enabled === true && form.email.trim().toLowerCase() !== client.email;

  const close = useUnsavedDialog({
    id: "client-dialog",
    isDirty: JSON.stringify(form) !== JSON.stringify(savedForm),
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
