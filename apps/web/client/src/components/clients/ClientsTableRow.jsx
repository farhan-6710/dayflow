import { Pencil, Trash2 } from "lucide-react";

import ClientChip from "@/components/clients/ClientChip";
import DataTableRow from "@/components/shared/DataTableRow";
import RowActionsMenu from "@/components/shared/RowActionsMenu";
import ActiveStatusBadge from "@/components/shared/ActiveStatusBadge";
import { buildClientPath } from "@/constants/routes/workspaceRoutes";

// One client: its first letter, company, contact and status, with the row menu
export default function ClientsTableRow({ client, onEdit, onDelete }) {
  const actions = [
    { label: "Edit", icon: Pencil, onSelect: () => onEdit(client) },
    { label: "Delete", icon: Trash2, destructive: true, onSelect: () => onDelete(client) },
  ];
  const contact = [client.client_name, client.email].filter(Boolean).join(" · ");

  return (
    <DataTableRow
      to={buildClientPath(client.id)}
      label={`Open ${client.company_name}`}
      className="flex items-center gap-3 px-1 md:py-2.5"
    >
      <ClientChip client={client} className="size-10" />
      <div className="min-w-0 flex-1">
        <p className="truncate">{client.company_name}</p>
        <p className="truncate text-sm text-muted-foreground">
          {/* No room for the status chip on phones */}
          {!client.is_active && <span className="sm:hidden">Inactive · </span>}
          {contact || "No contact yet"}
        </p>
      </div>
      <div className="hidden sm:block">
        <ActiveStatusBadge active={client.is_active}>{client.is_active ? "Active" : "Inactive"}</ActiveStatusBadge>
      </div>
      <RowActionsMenu label={`Actions for ${client.company_name}`} actions={actions} />
    </DataTableRow>
  );
}
