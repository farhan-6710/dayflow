import { Filter } from "lucide-react";

import ActiveStatusTabs from "@/components/shared/ActiveStatusTabs";
import ListingSearchInput from "@/components/shared/ListingSearchInput";
import ListingToolbar from "@/components/shared/ListingToolbar";
import OptionDropdown from "@/components/shared/OptionDropdown";
import { PROJECT_TYPE_FILTERS } from "@/constants/projects/directory";
import type { ActiveStatusFilterId } from "@/constants/shared/activeStatusFilter";
import type { Project } from "@/types/projects/project";

type ProjectsTableToolbarProps = {
  projects: Project[];
  isLoading: boolean;
  status: ActiveStatusFilterId;
  onStatusChange: (status: ActiveStatusFilterId) => void;
  type: string;
  onTypeChange: (type: string) => void;
  search: string;
  onSearchChange: (search: string) => void;
};

export default function ProjectsTableToolbar({
  projects,
  isLoading,
  status,
  onStatusChange,
  type,
  onTypeChange,
  search,
  onSearchChange,
}: ProjectsTableToolbarProps) {
  const activeCount = projects.filter((project) => project.is_active).length;

  // Left out while loading, so the tabs never show a false zero
  const counts = { all: projects.length, active: activeCount, inactive: projects.length - activeCount };

  return (
    <ListingToolbar
      tabs={
        <ActiveStatusTabs
          value={status}
          onChange={onStatusChange}
          labels={{ all: "All Projects", active: "Active", inactive: "Inactive" }}
          counts={isLoading ? undefined : counts}
        />
      }
      filter={
        <OptionDropdown
          label="Filter by project type"
          value={type}
          onChange={onTypeChange}
          options={PROJECT_TYPE_FILTERS}
          icon={Filter}
          className="w-auto"
        />
      }
      search={<ListingSearchInput value={search} onChange={onSearchChange} placeholder="Search projects…" />}
    />
  );
}
