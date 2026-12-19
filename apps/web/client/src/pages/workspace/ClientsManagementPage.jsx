import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { CircleCheck, CircleOff, KeyRound, Plus, Users } from "lucide-react";
import { AnimatePresence } from "framer-motion";

import ClientFormDialog from "@/components/clients/ClientFormDialog";
import ClientsTable from "@/components/clients/ClientsTable";
import DeleteClientDialog from "@/components/clients/DeleteClientDialog";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PageHeader from "@/components/shared/PageHeader";
import SummaryStats from "@/components/shared/SummaryStats";
import { Button } from "@/components/ui/button";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { fetchClients } from "@/services/clients/clientsService";
import { newThisMonthLabel } from "@/utils/shared/newThisMonthLabel";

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

  // Render the clients page
  return (
    <>
      <PageHeader
        heading="Clients Management"
        description="Manage your client relationships and contact details in one place."
        actions={
          <Button variant="brand" size="lg" onClick={() => setEditing("new")}>
            <Plus aria-hidden="true" />
            New Client
          </Button>
        }
      />
      {clients.isError && (
        <div className="mb-4">
          <ErrorBanner message="Couldn't load your clients." onRetry={() => clients.refetch()} />
        </div>
      )}
      {!clients.isLoadingError && (
        <div className="grid min-w-0 grid-cols-1 gap-4">
          <SummaryStats
            isLoading={clients.isPending}
            items={[
              {
                id: "total",
                label: "Total Clients",
                value: clientList.length,
                icon: Users,
                art: "line",
                trend: newThisMonthLabel(clientList),
              },
              { id: "active", label: "Active Clients", value: activeCount, icon: CircleCheck, art: "rings", tone: "success" },
              { id: "inactive", label: "Inactive", value: clientList.length - activeCount, icon: CircleOff, art: "dots" },
              { id: "portal", label: "Portal Access", value: portalCount, icon: KeyRound, art: "dots" },
            ]}
          />
          <ClientsTable
            clients={clientList}
            isLoading={clients.isPending}
            onCreate={() => setEditing("new")}
            onEdit={setEditing}
            onDelete={askToDelete}
          />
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
