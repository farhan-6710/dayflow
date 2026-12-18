export type ReferenceLink = {
  id: string;
  user_id: string;
  url: string;
  label: string | null;
  created_at: string;
  updated_at: string;
};

export type ProjectReferenceLink = ReferenceLink & { project_id: string };

export type NoteReferenceLink = ReferenceLink & { note_id: string };

export type ReferenceLinkInput = {
  url: string;
  label: string | null;
};
