import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { AnimatePresence } from "framer-motion";

import ClientFormDialog from "@/components/clients/ClientFormDialog";
import ClientChip from "@/components/clients/ClientChip";
import ClientsTable from "@/components/clients/ClientsTable";
import DeleteClientDialog from "@/components/clients/DeleteClientDialog";
import RecentClients from "@/components/clients/RecentClients";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PageHeader from "@/components/shared/PageHeader";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { cn } from "@/lib/utils";
import { fetchClients } from "@/services/clients/clientsService";

/** Overlapping circles with the first letter of a few clients, as on the projects page. */
function ClientAvatars({ clients }) {
  return (
    <div aria-hidden="true" className="flex">
      {clients.map((client) => (
        <ClientChip
          key={client.id}
          client={client}
          className="border-3 border-card not-first:-ml-3 max-sm:nth-4:hidden sm:size-14 sm:text-xl sm:not-first:-ml-4"
        />
      ))}
    </div>
  );
}

// The list of clients
export default function ClientsManagementPage() {
  // The open dialogs, null when closed
  const [editing, setEditing] = useState(null);
  const [deleting, setDeleting] = useState(null);

  // Fetch the clients using the clients API
  const clients = useQuery({
    queryKey: QUERY_KEYS.CLIENTS,
    queryFn: fetchClients,
  });

  // Deleting from the edit dialog closes it and asks first
  const askToDelete = (client) => {
    setEditing(null);
    setDeleting(client);
  };

  const clientList = clients.data ?? [];
  const activeCount = clientList.filter((client) => client.is_active).length;
  const portalCount = clientList.filter((client) => client.portal_enabled).length;

  // The clients that changed last, newest first
  const recentClients = [...clientList].sort((a, b) => new Date(b.updated_at) - new Date(a.updated_at));

  // Render the clients page
  return (
    <>
      <PageHeader
        heading="Clients Management"
        // A blank line until the clients are there, so nothing jumps
        description={clients.data ? `${activeCount} active, ${portalCount} with portal access` : "\u00a0"}
        aside={<ClientAvatars clients={recentClients.slice(0, 4)} />}
      />
      {clients.isError && (
        <div className="mb-4">
          <ErrorBanner message="Couldn't load your clients." onRetry={() => clients.refetch()} />
        </div>
      )}
      {!clients.isLoadingError && (
        <div className={cn("grid min-w-0 items-start gap-4", (clients.isPending || clientList.length > 0) && "xl:grid-cols-[minmax(0,1fr)_20rem]")}>
          <ClientsTable
            clients={clientList}
            isLoading={clients.isPending}
            onCreate={() => setEditing("new")}
            onEdit={setEditing}
            onDelete={askToDelete}
          />
          {/* Beside the list on wide screens only, and it stays there while the list scrolls */}
          {clientList.length > 0 && (
            <div className="hidden min-w-0 xl:sticky xl:top-4 xl:block">
              <RecentClients clients={recentClients.slice(0, 5)} />
            </div>
          )}
        </div>
      )}
      <AnimatePresence>
        {editing && (
          <ClientFormDialog
            key={editing === "new" ? "new" : editing.id}
            client={editing === "new" ? null : editing}
            onClose={() => setEditing(null)}
            onDelete={askToDelete}
          />
        )}
      </AnimatePresence>
      <AnimatePresence>
        {deleting && <DeleteClientDialog key={deleting.id} client={deleting} onClose={() => setDeleting(null)} />}
      </AnimatePresence>
    </>
  );
}
