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
