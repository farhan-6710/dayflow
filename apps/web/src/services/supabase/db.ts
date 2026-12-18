// Database Table & Select Field constants for DayFlow.
// All services import from here instead of using inline string names.

export const DB = {
  PROFILES: {
    TABLE: "df_profiles",
    SELECT: "id, display_name, avatar_url",
    SETTINGS_SELECT: "page_transitions, in_app_reminders, email_updates, desktop_alerts, weekly_digest",
  },
  PROJECTS: {
    TABLE: "df_projects",
    SELECT:
      "id, user_id, name, color_hex, is_active, project_for, sort_order, created_at, updated_at, project_for_client:df_clients!project_for(company_name)",
  },
  CLIENTS: {
    TABLE: "df_clients",
    SELECT:
      "id, owner_user_id, company_name, client_name, mobile_number, email, secondary_contact_name, secondary_contact_number, website_url, is_active, portal_enabled, auth_user_id, created_at, updated_at",
  },
  CLIENT_MESSAGES: {
    TABLE: "df_client_messages",
    SELECT: "id, client_id, body, created_at, updated_at",
  },
  TASKS: {
    TABLE: "df_tasks",
    SELECT:
      "id, user_id, title, description, status, priority, due_date, due_time, sort_order, created_at, updated_at",
  },
  TODOS: {
    TABLE: "df_todos",
    SELECT:
      "id, user_id, title, description, status, sort_order, created_at",
  },
  NOTES: {
    TABLE: "df_notes",
    SELECT:
      "id, user_id, project_id, title, body, category, sort_order, created_at, updated_at",
  },
  PROJECT_REFERENCE_LINKS: {
    TABLE: "df_project_links",
    SELECT: "id, project_id, user_id, url, label, created_at",
  },
  NOTE_REFERENCE_LINKS: {
    TABLE: "df_note_links",
    SELECT: "id, note_id, user_id, url, label, created_at",
  },
  REMINDERS: {
    TABLE: "df_reminders",
    SELECT:
      "id, user_id, title, description, reminder_time, days_of_week, is_disabled, disabled_until, created_at",
  },
  NOTIFICATIONS: {
    TABLE: "df_notifications",
    SELECT:
      "id, user_id, notification_type, title, message, status, related_id, created_at",
  },
  CLIENT_ACTIVITY_TASKS: {
    TABLE: "df_activity_tasks",
    SELECT:
      "id, project_id, title, description, priority, status, eta_date, eta_time, raised_by, created_at",
  },
  CLIENT_ACTIVITY_MEETINGS: {
    TABLE: "df_activity_meetings",
    SELECT:
      "id, project_id, title, description, status, from_date, from_time, to_date, to_time, venue, raised_by, created_at",
  },
  CLIENT_ACTIVITY_CALLS: {
    TABLE: "df_activity_calls",
    SELECT:
      "id, project_id, title, description, status, start_date, start_time, duration_minutes, raised_by, created_at",
  },
} as const;

/** Storage buckets. `note-images` is public: files sit under `<user id>/`, see migration 006. */
export const STORAGE = {
  NOTE_IMAGES: "note-images",
} as const;
