import type { NoteCategory } from "@/constants/notes/noteCategories";
import { normalizeNote, sortByOrder } from "@/services/notes/noteMapping";
import { DB } from "@/services/supabase/db";
import { supabase } from "@/services/supabase/supabaseClient";
import type { Note } from "@/types/notes/note";

type CreateNoteInput = {
  project_id?: string | null;
  title: string;
  body?: string | null;
  category?: NoteCategory | null;
};

/** Notes where `column` equals `value`, in the user's drag order. */
async function fetchNotesWhere(column: "user_id" | "project_id", value: string): Promise<Note[]> {
  const { data, error } = await supabase
    .from(DB.NOTES.TABLE)
    .select(DB.NOTES.SELECT)
    .eq(column, value)
    .order("sort_order", { ascending: true })
    .order("updated_at", { ascending: false });

  if (error) throw error;
  return ((data as Note[]) ?? []).map(normalizeNote).sort(sortByOrder);
}

export function fetchNotes(userId: string): Promise<Note[]> {
  return fetchNotesWhere("user_id", userId);
}

export async function fetchNoteById(id: string): Promise<Note | null> {
  const { data, error } = await supabase
    .from(DB.NOTES.TABLE)
    .select(DB.NOTES.SELECT)
    .eq("id", id)
    .maybeSingle();

  if (error) throw error;
  return data ? normalizeNote(data as Note) : null;
}

export function fetchNotesByProject(projectId: string): Promise<Note[]> {
  return fetchNotesWhere("project_id", projectId);
}

export async function createNote(userId: string, input: CreateNoteInput): Promise<Note> {
  let existingQuery = supabase.from(DB.NOTES.TABLE).select("id");

  if (input.project_id) {
    existingQuery = existingQuery.eq("project_id", input.project_id);
  } else {
    existingQuery = existingQuery.eq("user_id", userId).is("project_id", null);
  }

  const { data: existingRows, error: existingError } = await existingQuery.order(
    "sort_order",
    { ascending: true },
  );

  if (existingError) throw existingError;

  const { data, error } = await supabase
    .from(DB.NOTES.TABLE)
    .insert({
      user_id: userId,
      project_id: input.project_id ?? null,
      title: input.title,
      body: input.body ?? null,
      category: input.category ?? null,
      sort_order: 1,
    })
    .select(DB.NOTES.SELECT)
    .single();

  if (error) throw error;

  const created = normalizeNote(data as Note);
  const orderedIds = [
    created.id,
    ...((existingRows as { id: string }[] | null) ?? []).map((row) => row.id),
  ];
  await reorderNotes(orderedIds);

  return { ...created, sort_order: 1 };
}

export async function updateNote(
  id: string,
  updates: Partial<Pick<Note, "title" | "body" | "category">>,
): Promise<Note> {
  const { data, error } = await supabase
    .from(DB.NOTES.TABLE)
    .update(updates)
    .eq("id", id)
    .select(DB.NOTES.SELECT)
    .single();

  if (error) throw error;
  return normalizeNote(data as Note);
}

export async function reorderNotes(orderedIds: string[]): Promise<void> {
  if (orderedIds.length === 0) return;

  const results = await Promise.all(
    orderedIds.map((id, index) => supabase.from(DB.NOTES.TABLE).update({ sort_order: index + 1 }).eq("id", id)),
  );
  const failed = results.find((result) => result.error);
  if (failed?.error) throw failed.error;
}

export async function deleteNote(id: string): Promise<void> {
  const { error } = await supabase.from(DB.NOTES.TABLE).delete().eq("id", id);
  if (error) throw error;
}
