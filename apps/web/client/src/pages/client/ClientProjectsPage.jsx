import { useState } from "react";
import { useQuery } from "@tanstack/react-query";

import DirectoryTable from "@/components/shared/DirectoryTable";
import DirectoryTableRow from "@/components/shared/DirectoryTableRow";
import ErrorBanner from "@/components/shared/ErrorBanner";
import ListingSearchInput from "@/components/shared/ListingSearchInput";
import PageHeader from "@/components/shared/PageHeader";
import ProjectChip from "@/components/shared/ProjectChip";
import TablePagination from "@/components/shared/TablePagination";
import { buildClientProjectPath } from "@/constants/routes/clientPortalRoutes";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { usePagination } from "@/hooks/shared/usePagination";
import { cn } from "@/lib/utils";
import { fetchPortalProjects } from "@/services/client-portal/clientPortalService";
import { matchesListingSearch } from "@/utils/shared/listingSearch";

const GRID_CLASS = "md:grid-cols-[minmax(0,1fr)_minmax(0,14rem)]";

// The projects freelancers shared with this client
export default function ClientProjectsPage() {
  const [search, setSearch] = useState("");

  // Fetch the projects shared with this client using the portal API
  const projects = useQuery({
    queryKey: QUERY_KEYS.PROJECTS_OF_PORTAL,
    queryFn: fetchPortalProjects,
  });

  // Get the projects that match the search, then one page of them
  const isFiltered = search.trim() !== "";
  const visibleProjects = (projects.data ?? []).filter((project) =>
    matchesListingSearch(search, [project.name, project.provider_name]),
  );
  const pagination = usePagination(visibleProjects, search);

  // Render the projects page
  return (
    <>
      <PageHeader heading="Projects" description="Everything your freelancers have shared with you." />
      {projects.isError && (
        <div className="mb-4">
          <ErrorBanner message="Couldn't load your projects." onRetry={() => projects.refetch()} />
        </div>
      )}
      {!projects.isLoadingError && (
        <DirectoryTable
          art="projects"
          gridClass={GRID_CLASS}
          columns={[{ label: "Project" }, { label: "Freelancer" }]}
          isLoading={projects.isPending}
          isEmpty={visibleProjects.length === 0}
          emptyImage={isFiltered ? "icon-empty-search" : "icon-empty-projects"}
          emptyTitle={isFiltered ? "No matching projects" : "No projects yet"}
          emptyDescription={
            isFiltered ? "Try a different search." : "Projects appear here once a freelancer shares them with you."
          }
          headerAside={<ListingSearchInput value={search} onChange={setSearch} placeholder="Search projects…" />}
          footer={<TablePagination pagination={pagination} noun="projects" />}
        >
          {pagination.pageItems.map((project, index) => (
            <DirectoryTableRow
              key={project.id}
              to={buildClientProjectPath(project.id)}
              label={`Open ${project.name}`}
              className={cn("grid items-center gap-x-4 gap-y-1 md:py-2", GRID_CLASS)}
            >
              <div className="flex min-w-0 items-center gap-3">
                <span className="w-6 shrink-0 text-right text-sm tabular-nums">{pagination.rangeStart + index}.</span>
                <ProjectChip color={project.color_hex} />
                <span className="truncate">{project.name}</span>
              </div>
              {/* On phones the name sits under the project's name, past the number and the chip */}
              <p className="truncate pl-21 text-sm text-muted-foreground md:pl-0">{project.provider_name}</p>
            </DirectoryTableRow>
          ))}
        </DirectoryTable>
      )}
    </>
  );
}
