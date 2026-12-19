import { Filter } from "lucide-react";

import ActiveStatusTabs from "@/components/shared/ActiveStatusTabs";
import ListingSearchInput from "@/components/shared/ListingSearchInput";
import ListingToolbar from "@/components/shared/ListingToolbar";
import OptionDropdown from "@/components/shared/OptionDropdown";
import { CLIENT_PORTAL_FILTERS } from "@/constants/clients/directory";

// Search and status filter above the clients table
export default function ClientsTableToolbar({
  clients,
  isLoading,
  status,
  onStatusChange,
  portal,
  onPortalChange,
  search,
  onSearchChange,
}) {
  const activeCount = clients.filter((client) => client.is_active).length;

  // Left out while loading, so the tabs never show a false zero
  const counts = { all: clients.length, active: activeCount, inactive: clients.length - activeCount };

  return (
    <ListingToolbar
      tabs={
        <ActiveStatusTabs
          value={status}
          onChange={onStatusChange}
          labels={{ all: "All Clients", active: "Active", inactive: "Inactive" }}
          counts={isLoading ? undefined : counts}
        />
      }
      filter={
        <OptionDropdown
          label="Filter by portal access"
          value={portal}
          onChange={onPortalChange}
          options={CLIENT_PORTAL_FILTERS}
          icon={Filter}
          className="w-auto"
        />
      }
      search={<ListingSearchInput value={search} onChange={onSearchChange} placeholder="Search clients, company or email…" />}
    />
  );
}
