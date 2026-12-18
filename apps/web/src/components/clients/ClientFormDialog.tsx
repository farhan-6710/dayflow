import { useState, type FormEvent } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";

import ClientFormFields from "@/components/clients/ClientFormFields";
import FormDialog from "@/components/shared/FormDialog";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { useUnsavedDialog } from "@/hooks/unsaved-changes/useUnsavedDialog";
import { createClient, updateClient } from "@/services/clients/clientsService";
import type { Client, ClientForm } from "@/types/clients/client";
import { showToast } from "@/utils/shared/showToast";

const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

type ClientFormDialogProps = {
  /** Null adds a new client */
  client: Client | null;
  onClose: () => void;
  onDelete: (client: Client) => void;
};

export default function ClientFormDialog({ client, onClose, onDelete }: ClientFormDialogProps) {
  const { user } = useAuth();
  const queryClient = useQueryClient();

  // The form starts from the saved client, or empty for a new one
  const savedForm: ClientForm = {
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

  // Update the client, or create a new one, then refresh the clients and close the dialog
  const saveMutation = useMutation({
    mutationFn: () => {
      const input = { ...form, companyName: form.companyName.trim() };
      return client ? updateClient(client.id, input) : createClient(user?.id ?? "", input);
    },
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.CLIENTS });
      showToast("success", client ? "Client updated." : "Client added.");
      onClose();
    },
    onError: (error) => showToast("error", error.message || "Couldn't save the client. Please try again."),
  });

  // Check the form, then save. Throws on failure, so the unsaved changes question stays open
  const save = async () => {
    if (!form.companyName.trim()) {
      showToast("error", "Enter the company or brand name.");
      throw new Error("The company name is required.");
    }
    if (form.email.trim() && !EMAIL_PATTERN.test(form.email.trim())) {
      showToast("error", "Enter a valid email address.");
      throw new Error("The email address is not valid.");
    }
    await saveMutation.mutateAsync();
  };

  // A new email may be another person, so the database turns portal access off
  const losesAccess = client?.portal_enabled === true && form.email.trim().toLowerCase() !== client.email;

  const close = useUnsavedDialog({
    id: "client-dialog",
    isDirty: JSON.stringify(form) !== JSON.stringify(savedForm),
    isCreate: !client,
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
