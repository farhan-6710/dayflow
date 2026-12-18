import { useState } from "react";
import { format } from "date-fns";
import { Pencil, Trash2 } from "lucide-react";
import { useNavigate } from "react-router";
import { AnimatePresence } from "framer-motion";

import ClientFormDialog from "@/components/clients/ClientFormDialog";
import DeleteClientDialog from "@/components/clients/DeleteClientDialog";
import { WORKSPACE_CLIENTS_MANAGEMENT_PATH } from "@/constants/routes/workspaceRoutes";
import PageHeader from "@/components/shared/PageHeader";
import RowActionsMenu from "@/components/shared/RowActionsMenu";
import StatusPill from "@/components/shared/StatusPill";
import { Button } from "@/components/ui/button";
import type { Client } from "@/types/clients/client";

// The client's initial, name, status and contact, with Edit and Delete
export default function ClientDetailHeader({ client }: { client: Client }) {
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
        leading={
          <span aria-hidden="true" className="flex size-14 items-center justify-center rounded-xl bg-primary text-2xl text-primary-foreground">
            {client.company_name.charAt(0).toUpperCase()}
          </span>
        }
        heading={<span className="break-words">{client.company_name}</span>}
        description={
          <span className="flex flex-wrap items-center gap-x-3 gap-y-1 text-sm">
            <StatusPill active={client.is_active}>{client.is_active ? "Active" : "Inactive"}</StatusPill>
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
            onDeleted={() => void navigate(WORKSPACE_CLIENTS_MANAGEMENT_PATH)}
          />
        )}
      </AnimatePresence>
    </>
  );
}
