import type { NoteCategory } from "@/shared/constants/noteCategories";

export type Profile = {
  id: string;
  display_name: string | null;
  avatar_url: string | null;
  created_at: string;
  updated_at: string;
};

/** On/off preferences from `user_settings` (migration 040). */
export type UserSettings = {
  page_transitions: boolean;
  in_app_reminders: boolean;
  email_updates: boolean;
  desktop_alerts: boolean;
  weekly_digest: boolean;
};

export type UserSettingKey = keyof UserSettings;

export type Client = {
  id: string;
  owner_user_id: string;
  company_name: string;
  client_name: string | null;
  mobile_number: string | null;
  email: string | null;
  secondary_contact_name: string | null;
  secondary_contact_number: string | null;
  website_url: string | null;
  is_active: boolean;
  auth_user_id: string | null;
  created_at: string;
  updated_at: string;
};

export type Project = {
  id: string;
  user_id: string;
  name: string;
  color_hex: string;
  is_active: boolean;
  project_for: string | null;
  project_for_label: string;
  sort_order: number;
  created_at: string;
  updated_at: string;
};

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

export type CreateReferenceLinkInput = {
  url: string;
  label?: string | null;
};
export type CreateProjectReferenceLinkInput = CreateReferenceLinkInput;
export type CreateNoteReferenceLinkInput = CreateReferenceLinkInput;
