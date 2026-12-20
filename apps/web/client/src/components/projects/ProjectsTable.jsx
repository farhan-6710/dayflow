import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { Folder, Plus } from "lucide-react";

import ProjectsTableRow from "@/components/projects/ProjectsTableRow";
import ProjectsTableToolbar from "@/components/projects/ProjectsTableToolbar";
import DirectoryTable from "@/components/shared/DirectoryTable";
import PanelHeading from "@/components/shared/PanelHeading";
import SortableList from "@/components/shared/SortableList";
import TablePagination from "@/components/shared/TablePagination";
import { Button } from "@/components/ui/button";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { usePagination } from "@/hooks/shared/usePagination";
import { reorderProjects } from "@/services/projects/projectsService";
import { filterByActiveStatus } from "@/utils/shared/activeStatusFilterUtils";
import { matchesListingSearch } from "@/utils/shared/listingSearch";
import { reorderItems } from "@/utils/shared/reorderItems";
import { showToast } from "@/utils/shared/showToast";

// The list of projects, as on mobile, with its filters, pages, empty state and drag to reorder
export default function ProjectsTable({ projects, isLoading, onCreate, onEdit, onDelete }) {
  const queryClient = useQueryClient();

  // The filters above the table
  const [status, setStatus] = useState("all");
  const [type, setType] = useState("all");
  const [search, setSearch] = useState("");

  // Save the new order, then reload it
  const reorderMutation = useMutation({
    mutationFn: reorderProjects,
    onError: (error) => showToast("error", error.message),
    onSettled: () => {
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.PROJECTS });
    },
  });

  // Show the new order at once, then save it
  const reorder = (ids) => {
    const { items, orderedIds } = reorderItems(projects, ids);
    queryClient.setQueryData(QUERY_KEYS.PROJECTS, items);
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
      title={
        <>
          <PanelHeading icon={Folder} title="Your projects" />
          <p className="mt-1 text-sm text-muted-foreground">Notes, links and client activities</p>
        </>
      }
      action={
        <Button variant="brand" size="lg" onClick={onCreate}>
          <Plus aria-hidden="true" />
          New Project
        </Button>
      }
      isLoading={isLoading}
      isEmpty={filteredProjects.length === 0}
      emptyImage={isFiltered ? "icon-empty-search" : "icon-empty-projects"}
      emptyTitle={isFiltered ? "No matching projects" : "No projects yet"}
      emptyDescription={
        isFiltered
          ? "Try a different search or status."
          : "Create a project to keep its notes, links and client activities together."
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
      tab={status}
      footer={<TablePagination pagination={pagination} noun="projects" />}
    >
      <SortableList ids={pagination.pageItems.map((project) => project.id)} onReorder={reorder}>
        {pagination.pageItems.map((project) => (
          <ProjectsTableRow
            key={project.id}
            project={project}
            onEdit={onEdit}
            onDelete={onDelete}
          />
        ))}
      </SortableList>
    </DirectoryTable>
  );
}
