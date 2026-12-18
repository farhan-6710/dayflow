import { isNoteCategory } from "@/constants/notes/noteCategories";
import type { Note } from "@/types/notes/note";

/** Drag order first, then most recently edited. */
export function sortByOrder(a: Note, b: Note) {
  if (a.sort_order !== b.sort_order) return a.sort_order - b.sort_order;
  return b.updated_at.localeCompare(a.updated_at);
}

export function normalizeNote(row: Note): Note {
  return {
    ...row,
    sort_order: row.sort_order ?? 0,
    category: isNoteCategory(row.category) ? row.category : null,
  };
}
