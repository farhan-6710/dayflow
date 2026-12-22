import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { FileText, Plus } from "lucide-react";
import { AnimatePresence } from "framer-motion";
import { Link } from "react-router";

import DeleteNoteDialog from "@/components/notes/DeleteNoteDialog";
import ProjectNotesTableRow from "@/components/projects/ProjectNotesTableRow";
import DataTable from "@/components/shared/DataTable";
import TableSearchInput from "@/components/shared/TableSearchInput";
import PanelHeading from "@/components/shared/PanelHeading";
import SortableList from "@/components/shared/SortableList";
import { Button } from "@/components/ui/button";
import { noteCategoryLabel } from "@/constants/notes/noteCategories";
import { NOTES_GRID_CLASS, notesColumns } from "@/constants/projects/projectsTable";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { buildProjectNotePath } from "@/constants/routes/workspaceRoutes";
import { reorderNotes } from "@/services/notes/notesService";
import { matchesTableSearch } from "@/utils/shared/tableSearch";
import { reorderItems } from "@/utils/shared/reorderItems";
import { showToast } from "@/utils/shared/showToast";

// Opens the note editor on an empty note
function AddNoteButton({ projectId }) {
  return (
    <Button asChild variant="brand" className="h-10">
      <Link to={buildProjectNotePath(projectId, "new")}>
        <Plus aria-hidden="true" />
        Add Note
      </Link>
    </Button>
  );
}

// The notes of a project, with search and drag to reorder
export default function ProjectNotesTable({ project, notes }) {
  const queryClient = useQueryClient();
  const [search, setSearch] = useState("");
  const [deleting, setDeleting] = useState(null);

  // Save the new order, then reload it
  const reorderMutation = useMutation({
    mutationFn: reorderNotes,
    onError: (error) => showToast("error", error.message),
    onSettled: () => {
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.NOTES_OF_PROJECT(project.id) });
    },
  });

  // Show the new order at once, then save it
  const reorder = (ids) => {
    const { items, orderedIds } = reorderItems(notes, ids);
    queryClient.setQueryData(QUERY_KEYS.NOTES_OF_PROJECT(project.id), items);
    reorderMutation.mutate(orderedIds);
  };

  // Get the notes that match the search
  const isFiltered = search.trim() !== "";
  const filteredNotes = notes.filter((note) =>
    matchesTableSearch(search, [note.title, note.body, noteCategoryLabel(note.category)]),
  );

  return (
    <>
      <DataTable
        title={<PanelHeading icon={FileText} title="Notes" />}
        gridClass={NOTES_GRID_CLASS}
        columns={notesColumns}
        isEmpty={filteredNotes.length === 0}
        emptyImage={isFiltered ? "icon-empty-search" : "icon-empty-notes"}
        emptyTitle={isFiltered ? "No matching notes" : "No notes yet"}
        emptyDescription={
          isFiltered ? "Try a different search." : `Capture specs, meetings and research for ${project.name}.`
        }
        emptyAction={!isFiltered && project.is_active && <AddNoteButton projectId={project.id} />}
        action={project.is_active && <AddNoteButton projectId={project.id} />}
        headerAside={<TableSearchInput value={search} onChange={setSearch} placeholder="Search notes…" />}
      >
        <SortableList ids={filteredNotes.map((note) => note.id)} onReorder={reorder}>
          {filteredNotes.map((note) => (
            <ProjectNotesTableRow key={note.id} projectId={project.id} note={note} onDelete={setDeleting} />
          ))}
        </SortableList>
      </DataTable>
      <AnimatePresence>
        {deleting && <DeleteNoteDialog key={deleting.id} note={deleting} onClose={() => setDeleting(null)} />}
      </AnimatePresence>
    </>
  );
}
