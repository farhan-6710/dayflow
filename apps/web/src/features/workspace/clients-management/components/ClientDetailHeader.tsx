import { format } from "date-fns";
import { Pencil, Trash2 } from "lucide-react";

import { PageHeader } from "@/shared/components/PageHeader";
import { RowActionsMenu } from "@/shared/components/RowActionsMenu";
import { StatusPill } from "@/shared/components/StatusPill";
import type { Client } from "@/shared/types/types";
import { Button } from "@/shared/ui/button";

type ClientDetailHeaderProps = {
  client: Client;
  onEdit: () => void;
  onDelete: () => void;
};

/** Client initial, name, status and contact, with Edit and the Delete menu. */
export function ClientDetailHeader({ client, onEdit, onDelete }: ClientDetailHeaderProps) {
  return (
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
          {client.client_name ? <span>{client.client_name}</span> : null}
          <span>Updated {format(new Date(client.updated_at), "MMM d, yyyy")}</span>
        </span>
      }
      actions={
        <>
          <Button variant="outline" size="lg" onClick={onEdit}>
            <Pencil aria-hidden="true" />
            Edit Client
          </Button>
          <RowActionsMenu
            label={`More actions for ${client.company_name}`}
            actions={[{ label: "Delete", icon: Trash2, destructive: true, onSelect: onDelete }]}
          />
        </>
      }
    />
  );
}
