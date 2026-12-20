import { useState } from "react";
import { Plus, Users } from "lucide-react";

import ClientsTableRow from "@/components/clients/ClientsTableRow";
import ClientsTableToolbar from "@/components/clients/ClientsTableToolbar";
import DirectoryTable from "@/components/shared/DirectoryTable";
import PanelHeading from "@/components/shared/PanelHeading";
import TablePagination from "@/components/shared/TablePagination";
import { Button } from "@/components/ui/button";
import { usePagination } from "@/hooks/shared/usePagination";
import { getPortalStatus } from "@/utils/clients/getPortalStatus";
import { filterByActiveStatus } from "@/utils/shared/activeStatusFilterUtils";
import { matchesListingSearch } from "@/utils/shared/listingSearch";

// The list of clients, with its filters, pages and empty state
export default function ClientsTable({ clients, isLoading, onCreate, onEdit, onDelete }) {
  // The filters above the table
  const [status, setStatus] = useState("all");
  const [portal, setPortal] = useState("all");
  const [search, setSearch] = useState("");

  // Get the clients that match every filter, by name, then one page of them
  const sortedClients = filterByActiveStatus(clients, status)
    .filter((client) => portal === "all" || getPortalStatus(client) === portal)
    .filter((client) =>
      matchesListingSearch(search, [client.company_name, client.client_name, client.email, client.mobile_number]),
    )
    .sort((a, b) => a.company_name.localeCompare(b.company_name));
  const isFiltered = status !== "all" || portal !== "all" || search.trim() !== "";
  const pagination = usePagination(sortedClients, `${status}|${portal}|${search}`);

  return (
    <DirectoryTable
      title={
        <>
          <PanelHeading icon={Users} title="Your clients" />
          <p className="mt-1 text-sm text-muted-foreground">Contacts, projects and portal access</p>
        </>
      }
      action={
        <Button variant="brand" size="lg" onClick={onCreate}>
          <Plus aria-hidden="true" />
          New Client
        </Button>
      }
      isLoading={isLoading}
      isEmpty={sortedClients.length === 0}
      emptyImage={isFiltered ? "icon-empty-search" : "icon-empty-clients"}
      emptyTitle={isFiltered ? "No matching clients" : "No clients yet"}
      emptyDescription={
        isFiltered ? "Try a different search or status." : "Add a client to share projects and activities with them."
      }
      headerAside={
        <ClientsTableToolbar
          clients={clients}
          isLoading={isLoading}
          status={status}
          onStatusChange={setStatus}
          portal={portal}
          onPortalChange={setPortal}
          search={search}
          onSearchChange={setSearch}
        />
      }
      tab={status}
      footer={<TablePagination pagination={pagination} noun="clients" />}
    >
      {pagination.pageItems.map((client) => (
        <ClientsTableRow
          key={client.id}
          client={client}
          onEdit={onEdit}
          onDelete={onDelete}
        />
      ))}
    </DirectoryTable>
  );
}
