import { Filter } from "lucide-react";

import ActiveStatusTabs from "@/components/shared/ActiveStatusTabs";
import ListingSearchInput from "@/components/shared/ListingSearchInput";
import OptionDropdown from "@/components/shared/OptionDropdown";
import { CLIENT_PORTAL_FILTERS } from "@/constants/clients/directory";

// Status tabs, search and portal access above the clients table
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
    <div className="flex min-w-0 flex-wrap items-center justify-between gap-3">
      <ActiveStatusTabs
        value={status}
        onChange={onStatusChange}
        labels={{ all: "All", active: "Active", inactive: "Inactive" }}
        counts={isLoading ? undefined : counts}
      />
      <div className="flex min-w-0 flex-1 basis-72 items-center gap-2 lg:max-w-md">
        <div className="min-w-0 flex-1">
          <ListingSearchInput value={search} onChange={onSearchChange} placeholder="Search clients…" />
        </div>
        <OptionDropdown
          label="Filter by portal access"
          value={portal}
          onChange={onPortalChange}
          options={CLIENT_PORTAL_FILTERS}
          icon={Filter}
          className="w-auto"
        />
      </div>
    </div>
  );
}
