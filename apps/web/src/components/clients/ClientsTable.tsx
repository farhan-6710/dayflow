import { useState } from "react";
import { Plus } from "lucide-react";

import ClientsTableRow from "@/components/clients/ClientsTableRow";
import ClientsTableToolbar from "@/components/clients/ClientsTableToolbar";
import DirectoryTable from "@/components/shared/DirectoryTable";
import TablePagination from "@/components/shared/TablePagination";
import { Button } from "@/components/ui/button";
import { CLIENT_SORT_COLUMNS, CLIENTS_GRID_CLASS, type ClientSortKey } from "@/constants/clients/directory";
import type { ActiveStatusFilterId } from "@/constants/shared/activeStatusFilter";
import { usePagination } from "@/hooks/shared/usePagination";
import type { Client } from "@/types/clients/client";
import { getPortalStatus } from "@/utils/clients/getPortalStatus";
import { filterByActiveStatus } from "@/utils/shared/activeStatusFilterUtils";
import { matchesListingSearch } from "@/utils/shared/listingSearch";

type ClientsTableProps = {
  clients: Client[];
  isLoading: boolean;
  onCreate: () => void;
  onEdit: (client: Client) => void;
  onDelete: (client: Client) => void;
};

export default function ClientsTable({ clients, isLoading, onCreate, onEdit, onDelete }: ClientsTableProps) {
  // The filters above the table
  const [status, setStatus] = useState<ActiveStatusFilterId>("all");
  const [portal, setPortal] = useState("all");
  const [search, setSearch] = useState("");

  // The column the table is sorted by
  const [sortKey, setSortKey] = useState<ClientSortKey>("company_name");
  const [direction, setDirection] = useState<"asc" | "desc">("asc");

  // Clicking the sorted column turns the order around
  const sortBy = (key: ClientSortKey) => {
    setDirection(key === sortKey && direction === "asc" ? "desc" : "asc");
    setSortKey(key);
  };

  // Get the clients that match every filter, sorted, then one page of them
  const sortedClients = filterByActiveStatus(clients, status)
    .filter((client) => portal === "all" || getPortalStatus(client) === portal)
    .filter((client) =>
      matchesListingSearch(search, [client.company_name, client.client_name, client.email, client.mobile_number]),
    )
    .sort((a, b) => (a[sortKey] ?? "").localeCompare(b[sortKey] ?? "") * (direction === "asc" ? 1 : -1));
  const isFiltered = status !== "all" || portal !== "all" || search.trim() !== "";
  const pagination = usePagination(sortedClients, `${status}|${portal}|${search}|${sortKey}|${direction}`);

  return (
    <DirectoryTable
      gridClass={CLIENTS_GRID_CLASS}
      columns={[
        ...CLIENT_SORT_COLUMNS.map((column) => ({
          label: column.label,
          onSort: () => sortBy(column.key),
          sortDirection: column.key === sortKey ? direction : null,
        })),
        { label: "Status" },
        { label: "Actions", align: "right" },
      ]}
      isLoading={isLoading}
      isEmpty={sortedClients.length === 0}
      emptyImage={isFiltered ? "icon-empty-search" : "icon-empty-clients"}
      emptyTitle={isFiltered ? "No matching clients" : "No clients yet"}
      emptyDescription={
        isFiltered ? "Try a different search or status." : "Add a client to share projects and activities with them."
      }
      emptyAction={
        !isFiltered && (
          <Button size="lg" onClick={onCreate}>
            <Plus aria-hidden="true" />
            New Client
          </Button>
        )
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
      footer={<TablePagination pagination={pagination} noun="clients" />}
    >
      {pagination.pageItems.map((client, index) => (
        <ClientsTableRow
          key={client.id}
          client={client}
          position={pagination.rangeStart + index}
          onEdit={onEdit}
          onDelete={onDelete}
        />
      ))}
    </DirectoryTable>
  );
}
