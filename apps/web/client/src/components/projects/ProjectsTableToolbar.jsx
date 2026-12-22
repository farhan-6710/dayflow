import { Filter } from "lucide-react";

import ActiveStatusTabs from "@/components/shared/ActiveStatusTabs";
import TableSearchInput from "@/components/shared/TableSearchInput";
import OptionDropdown from "@/components/shared/OptionDropdown";
import { PROJECT_TYPE_FILTERS } from "@/constants/projects/projectsTable";

// Status tabs, search and type above the projects table
export default function ProjectsTableToolbar({
  projects,
  isLoading,
  status,
  onStatusChange,
  type,
  onTypeChange,
  search,
  onSearchChange,
}) {
  const activeCount = projects.filter((project) => project.is_active).length;

  // Left out while loading, so the tabs never show a false zero
  const counts = { all: projects.length, active: activeCount, inactive: projects.length - activeCount };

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
          <TableSearchInput value={search} onChange={onSearchChange} placeholder="Search projects…" />
        </div>
        <OptionDropdown
          label="Filter by project type"
          value={type}
          onChange={onTypeChange}
          options={PROJECT_TYPE_FILTERS}
          icon={Filter}
          className="w-auto"
        />
      </div>
    </div>
  );
}
