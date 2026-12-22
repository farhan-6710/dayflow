import { useState } from "react";
import { format } from "date-fns";
import { Pencil, Trash2 } from "lucide-react";
import { useNavigate } from "react-router";
import { AnimatePresence } from "framer-motion";

import ClientChip from "@/components/clients/ClientChip";
import ClientFormDialog from "@/components/clients/ClientFormDialog";
import DeleteClientDialog from "@/components/clients/DeleteClientDialog";
import { WORKSPACE_CLIENTS_MANAGEMENT_PATH } from "@/constants/routes/workspaceRoutes";
import PageHeader from "@/components/shared/PageHeader";
import RowActionsMenu from "@/components/shared/RowActionsMenu";
import ActiveStatusBadge from "@/components/shared/ActiveStatusBadge";
import { Button } from "@/components/ui/button";

// The client's initial, name, status and contact, with Edit and Delete
export default function ClientDetailHeader({ client }) {
  const navigate = useNavigate();
  const [editOpen, setEditOpen] = useState(false);
  const [deleteOpen, setDeleteOpen] = useState(false);

  // Deleting from the edit dialog closes it and asks first
  const askToDelete = () => {
    setEditOpen(false);
    setDeleteOpen(true);
  };

  return (
    <>
      <PageHeader
        leading={<ClientChip client={client} className="size-14 text-2xl" />}
        heading={<span className="break-words">{client.company_name}</span>}
        description={
          <span className="flex flex-wrap items-center gap-x-3 gap-y-1 text-sm">
            <ActiveStatusBadge active={client.is_active}>{client.is_active ? "Active" : "Inactive"}</ActiveStatusBadge>
            {client.client_name && <span>{client.client_name}</span>}
            <span>Updated {format(new Date(client.updated_at), "MMM d, yyyy")}</span>
          </span>
        }
        actions={
          <>
            <Button variant="outline" size="lg" onClick={() => setEditOpen(true)}>
              <Pencil aria-hidden="true" />
              Edit Client
            </Button>
            <RowActionsMenu
              label={`More actions for ${client.company_name}`}
              actions={[{ label: "Delete", icon: Trash2, destructive: true, onSelect: () => setDeleteOpen(true) }]}
            />
          </>
        }
      />
      <AnimatePresence>
        {editOpen && <ClientFormDialog key="dialog" client={client} onClose={() => setEditOpen(false)} onDelete={askToDelete} />}
      </AnimatePresence>
      <AnimatePresence>
        {deleteOpen && (
          <DeleteClientDialog
            key="dialog"
            client={client}
            onClose={() => setDeleteOpen(false)}
            onDeleted={() => navigate(WORKSPACE_CLIENTS_MANAGEMENT_PATH)}
          />
        )}
      </AnimatePresence>
    </>
  );
}
