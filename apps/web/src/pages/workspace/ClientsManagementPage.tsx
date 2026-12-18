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
import { useAuth } from "@/hooks/auth/useAuth";
import { fetchClients } from "@/services/clients/clientsService";
import type { Client } from "@/types/clients/client";
import { newThisMonthLabel } from "@/utils/shared/newThisMonthLabel";

export default function ClientsManagementPage() {
  const { user } = useAuth();
  const userId = user?.id ?? "";

  // The open dialogs, null when closed
  const [editing, setEditing] = useState<Client | "new" | null>(null);
  const [deleting, setDeleting] = useState<Client | null>(null);

  // Get the clients
  const clients = useQuery({
    queryKey: QUERY_KEYS.CLIENTS_OF_USER(userId),
    queryFn: () => fetchClients(userId),
  });

  // Deleting from the edit dialog closes it and asks first
  const askToDelete = (client: Client) => {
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
          <Button size="lg" onClick={() => setEditing("new")}>
            <Plus aria-hidden="true" />
            New Client
          </Button>
        }
      />
      {clients.isError && (
        <div className="mb-4">
          <ErrorBanner message="Couldn't load your clients." onRetry={() => void clients.refetch()} />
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
                trend: newThisMonthLabel(clientList),
              },
              { id: "active", label: "Active Clients", value: activeCount, icon: CircleCheck },
              { id: "inactive", label: "Inactive", value: clientList.length - activeCount, icon: CircleOff },
              { id: "portal", label: "Portal Access", value: portalCount, icon: KeyRound },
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
