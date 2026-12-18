import { useState } from "react";
import { useQuery } from "@tanstack/react-query";

import DirectoryTable from "@/components/shared/DirectoryTable";
import DirectoryTableRow from "@/components/shared/DirectoryTableRow";
import ErrorBanner from "@/components/shared/ErrorBanner";
import ListingSearchInput from "@/components/shared/ListingSearchInput";
import PageHeader from "@/components/shared/PageHeader";
import ProjectChip from "@/components/shared/ProjectChip";
import { buildClientProjectPath } from "@/constants/routes/clientPortalRoutes";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { cn } from "@/lib/utils";
import { fetchPortalProjects } from "@/services/client-portal/clientPortalService";
import { matchesListingSearch } from "@/utils/shared/listingSearch";

const GRID_CLASS = "md:grid-cols-[minmax(0,1fr)_minmax(0,14rem)]";

export default function ClientProjectsPage() {
  const { user } = useAuth();
  const userId = user?.id ?? "";
  const [search, setSearch] = useState("");

  // Get the projects shared with this client
  const projects = useQuery({
    queryKey: QUERY_KEYS.PROJECTS_OF_PORTAL(userId),
    queryFn: fetchPortalProjects,
  });

  // Get the projects that match the search
  const isFiltered = search.trim() !== "";
  const visibleProjects = (projects.data ?? []).filter((project) => 
    matchesListingSearch(search, [project.name, project.provider_name]),
  );

  // Render the projects page
  return (
    <>
      <PageHeader heading="Projects" description="Everything your freelancers have shared with you." />
      {projects.isError && (
        <div className="mb-4">
          <ErrorBanner message="Couldn't load your projects." onRetry={() => void projects.refetch()} />
        </div>
      )}
      {!projects.isLoadingError && (
        <DirectoryTable
          gridClass={GRID_CLASS}
          columns={[{ label: "Project" }, { label: "Freelancer" }]}
          isLoading={projects.isPending}
          isEmpty={visibleProjects.length === 0}
          emptyImage={isFiltered ? "icon-empty-search" : "icon-empty-projects"}
          emptyTitle={isFiltered ? "No matching projects" : "No projects yet"}
          emptyDescription={
            isFiltered ? "Try a different search." : "Projects appear here once a freelancer shares them with you."
          }
          headerAside={<ListingSearchInput value={search} onChange={setSearch} placeholder="Search projects" />}
        >
          {visibleProjects.map((project) => (
            <DirectoryTableRow
              key={project.id}
              to={buildClientProjectPath(project.id)}
              label={`Open ${project.name}`}
              className={cn("grid items-center gap-2 md:gap-4", GRID_CLASS)}
            >
              <div className="flex min-w-0 items-center gap-3">
                <ProjectChip name={project.name} color={project.color_hex} />
                <span className="truncate">{project.name}</span>
              </div>
              <p className="truncate text-sm text-muted-foreground">{project.provider_name}</p>
            </DirectoryTableRow>
          ))}
        </DirectoryTable>
      )}
    </>
  );
}
