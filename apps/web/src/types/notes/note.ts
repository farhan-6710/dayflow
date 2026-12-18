import type { NoteCategory } from "@/constants/notes/noteCategories";

export type Note = {
  id: string;
  user_id: string;
  project_id: string | null;
  title: string;
  body: string | null;
  category: NoteCategory | null;
  sort_order: number;
  created_at: string;
  updated_at: string;
};
