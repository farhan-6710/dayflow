import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { FileText } from "lucide-react";
import { AnimatePresence } from "framer-motion";

import DeleteNoteDialog from "@/components/notes/DeleteNoteDialog";
import AddNoteButton from "@/components/projects/AddNoteButton";
import ProjectNotesTableRow from "@/components/projects/ProjectNotesTableRow";
import DirectoryTable from "@/components/shared/DirectoryTable";
import ListingSearchInput from "@/components/shared/ListingSearchInput";
import PanelHeading from "@/components/shared/PanelHeading";
import SortableList from "@/components/shared/SortableList";
import { noteCategoryLabel } from "@/constants/notes/noteCategories";
import { NOTES_GRID_CLASS, notesColumns } from "@/constants/projects/directory";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { reorderNotes } from "@/services/notes/notesService";
import type { Note } from "@/types/notes/note";
import type { Project } from "@/types/projects/project";
import { matchesListingSearch } from "@/utils/shared/listingSearch";
import { reorderItems } from "@/utils/shared/reorderItems";
import { showToast } from "@/utils/shared/showToast";

type ProjectNotesTableProps = {
  project: Project;
  notes: Note[];
};

export default function ProjectNotesTable({ project, notes }: ProjectNotesTableProps) {
  const queryClient = useQueryClient();
  const [search, setSearch] = useState("");
  const [deleting, setDeleting] = useState<Note | null>(null);

  // Save the new order, then reload it
  const reorderMutation = useMutation({
    mutationFn: reorderNotes,
    onError: () => showToast("error", "Couldn't save the new order. Check your connection and try again."),
    onSettled: () => void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.NOTES_OF_PROJECT(project.id) }),
  });

  // Show the new order at once, then save it
  const reorder = (ids: string[]) => {
    const { items, orderedIds } = reorderItems(notes, ids);
    queryClient.setQueryData(QUERY_KEYS.NOTES_OF_PROJECT(project.id), items);
    reorderMutation.mutate(orderedIds);
  };

  // Get the notes that match the search
  const isFiltered = search.trim() !== "";
  const filteredNotes = notes.filter((note) =>
    matchesListingSearch(search, [note.title, note.body, noteCategoryLabel(note.category)]),
  );

  return (
    <>
      <DirectoryTable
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
        headerAside={<ListingSearchInput value={search} onChange={setSearch} placeholder="Search notes…" />}
      >
        <SortableList ids={filteredNotes.map((note) => note.id)} onReorder={reorder}>
          {filteredNotes.map((note) => (
            <ProjectNotesTableRow key={note.id} projectId={project.id} note={note} onDelete={setDeleting} />
          ))}
        </SortableList>
      </DirectoryTable>
      <AnimatePresence>
        {deleting && <DeleteNoteDialog key={deleting.id} note={deleting} onClose={() => setDeleting(null)} />}
      </AnimatePresence>
    </>
  );
}
