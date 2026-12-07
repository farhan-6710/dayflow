import { useMemo, useState } from "react";

import type { ActiveStatusFilterId } from "@/shared/constants/activeStatusFilter";
import { usePagination } from "@/shared/hooks/usePagination";
import type { Project } from "@/shared/types/types";
import { filterByActiveStatus } from "@/shared/utils/activeStatusFilterUtils";
import { matchesListingSearch } from "@/shared/utils/listingSearch";

/** Status tabs, type filter (client or personal) and search for the projects list, then one page of it. */
export function useProjectListFilters(projects: Project[]) {
  const [statusFilter, setStatusFilter] = useState<ActiveStatusFilterId>("all");
  const [searchQuery, setSearchQuery] = useState("");
  const [typeFilter, setTypeFilter] = useState("all");

  const filteredProjects = useMemo(
    () =>
      filterByActiveStatus(projects, statusFilter).filter(
        (project) =>
          (typeFilter === "all" || Boolean(project.project_for) === (typeFilter === "client")) &&
          matchesListingSearch(searchQuery, [project.name, project.project_for_label]),
      ),
    [projects, searchQuery, statusFilter, typeFilter],
  );
  const pagination = usePagination(filteredProjects, `${statusFilter}|${typeFilter}|${searchQuery}`);

  return {
    statusFilter,
    setStatusFilter,
    searchQuery,
    setSearchQuery,
    typeFilter,
    setTypeFilter,
    filteredProjects,
    pagination,
    isFiltered: statusFilter !== "all" || typeFilter !== "all" || searchQuery.trim().length > 0,
  };
}
