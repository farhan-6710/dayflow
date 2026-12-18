import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { Plus } from "lucide-react";

import ProjectsTableRow from "@/components/projects/ProjectsTableRow";
import ProjectsTableToolbar from "@/components/projects/ProjectsTableToolbar";
import DirectoryTable from "@/components/shared/DirectoryTable";
import SortableList from "@/components/shared/SortableList";
import TablePagination from "@/components/shared/TablePagination";
import { Button } from "@/components/ui/button";
import { PROJECTS_GRID_CLASS, projectsColumns } from "@/constants/projects/directory";
import type { ActiveStatusFilterId } from "@/constants/shared/activeStatusFilter";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { usePagination } from "@/hooks/shared/usePagination";
import { reorderProjects } from "@/services/projects/projectsService";
import type { Project } from "@/types/projects/project";
import { filterByActiveStatus } from "@/utils/shared/activeStatusFilterUtils";
import { matchesListingSearch } from "@/utils/shared/listingSearch";
import { reorderItems } from "@/utils/shared/reorderItems";
import { showToast } from "@/utils/shared/showToast";

type ProjectsTableProps = {
  projects: Project[];
  isLoading: boolean;
  onCreate: () => void;
  onEdit: (project: Project) => void;
  onDelete: (project: Project) => void;
};

export default function ProjectsTable({ projects, isLoading, onCreate, onEdit, onDelete }: ProjectsTableProps) {
  const { user } = useAuth();
  const queryClient = useQueryClient();

  // The filters above the table
  const [status, setStatus] = useState<ActiveStatusFilterId>("all");
  const [type, setType] = useState("all");
  const [search, setSearch] = useState("");

  // Save the new order, then reload it
  const reorderMutation = useMutation({
    mutationFn: reorderProjects,
    onError: () => showToast("error", "Couldn't save the new order. Check your connection and try again."),
    onSettled: () => void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.PROJECTS }),
  });

  // Show the new order at once, then save it
  const reorder = (ids: string[]) => {
    const { items, orderedIds } = reorderItems(projects, ids);
    queryClient.setQueryData(QUERY_KEYS.PROJECTS_OF_USER(user?.id ?? ""), items);
    reorderMutation.mutate(orderedIds);
  };

  // Get the projects that match every filter, then one page of them
  const filteredProjects = filterByActiveStatus(projects, status)
    .filter((project) => type !== "client" || project.project_for)
    .filter((project) => type !== "personal" || !project.project_for)
    .filter((project) => matchesListingSearch(search, [project.name, project.project_for_label]));
  const isFiltered = status !== "all" || type !== "all" || search.trim() !== "";
  const pagination = usePagination(filteredProjects, `${status}|${type}|${search}`);

  return (
    <DirectoryTable
      gridClass={PROJECTS_GRID_CLASS}
      columns={projectsColumns}
      isLoading={isLoading}
      isEmpty={filteredProjects.length === 0}
      emptyImage={isFiltered ? "icon-empty-search" : "icon-empty-projects"}
      emptyTitle={isFiltered ? "No matching projects" : "No projects yet"}
      emptyDescription={
        isFiltered
          ? "Try a different search or status."
          : "Create a project to keep its notes, links and client activities together."
      }
      emptyAction={
        !isFiltered && (
          <Button size="lg" onClick={onCreate}>
            <Plus aria-hidden="true" />
            New Project
          </Button>
        )
      }
      headerAside={
        <ProjectsTableToolbar
          projects={projects}
          isLoading={isLoading}
          status={status}
          onStatusChange={setStatus}
          type={type}
          onTypeChange={setType}
          search={search}
          onSearchChange={setSearch}
        />
      }
      footer={<TablePagination pagination={pagination} noun="projects" />}
    >
      <SortableList ids={pagination.pageItems.map((project) => project.id)} onReorder={reorder}>
        {pagination.pageItems.map((project, index) => (
          <ProjectsTableRow
            key={project.id}
            project={project}
            position={pagination.rangeStart + index}
            onEdit={onEdit}
            onDelete={onDelete}
          />
        ))}
      </SortableList>
    </DirectoryTable>
  );
}
