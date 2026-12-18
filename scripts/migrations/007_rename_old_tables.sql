-- 007 — Put the old database aside: every old table, constraint and index gets the prefix old_
-- No data is changed or deleted. 008 creates the new df_ tables, and scripts/db/copy_old_data.sql fills them.
-- Apps that use the old table names stop working here, so run 007, 008 and the copy right after each other.

-- 1. Rename the tables.
alter table public.profiles rename to old_profiles;
alter table public.user_settings rename to old_user_settings;
alter table public.clients rename to old_clients;
alter table public.client_conversation_messages rename to old_client_conversation_messages;
alter table public.projects rename to old_projects;
alter table public.project_reference_links rename to old_project_reference_links;
alter table public.notes rename to old_notes;
alter table public.note_reference_links rename to old_note_reference_links;
alter table public.tasks rename to old_tasks;
alter table public.todos rename to old_todos;
alter table public.reminders rename to old_reminders;
alter table public.notifications rename to old_notifications;
alter table public.client_activity_tasks rename to old_client_activity_tasks;
alter table public.client_activity_meetings rename to old_client_activity_meetings;
alter table public.client_activity_calls rename to old_client_activity_calls;

-- 2. Rename their constraints, then the indexes that are left (a primary key's index is renamed with it).
do $$
declare
  item record;
begin
  for item in
    select t.relname as table_name, c.conname as name from pg_constraint c
    join pg_class t on t.oid = c.conrelid
    where c.connamespace = 'public'::regnamespace and t.relname like 'old\_%'
  loop
    execute format('alter table public.%I rename constraint %I to %I', item.table_name, item.name, 'old_' || item.name);
  end loop;

  for item in
    select indexname as name from pg_indexes
    where schemaname = 'public' and tablename like 'old\_%' and indexname not like 'old\_%'
  loop
    execute format('alter index public.%I rename to %I', item.name, 'old_' || item.name);
  end loop;
end;
$$;

-- 3. Rename the old portal functions, so 008 can use their names.
-- handle_updated_at() and handle_new_user() keep their names: 008 uses them for the new tables.
alter function public.link_client_portal_user() rename to old_link_client_portal_user;
alter function public.fetch_client_portal_projects() rename to old_fetch_client_portal_projects;
alter function public.client_portal_can_access_project(uuid) rename to old_client_portal_can_access_project;
alter function public.client_portal_session_email() rename to old_client_portal_session_email;
alter function public.client_portal_resolved_email() rename to old_client_portal_resolved_email;

-- 4. Nobody reaches the old data through the app or the API any more.
revoke all on public.old_profiles, public.old_user_settings, public.old_clients,
  public.old_client_conversation_messages, public.old_projects, public.old_project_reference_links,
  public.old_notes, public.old_note_reference_links, public.old_tasks, public.old_todos, public.old_reminders,
  public.old_notifications, public.old_client_activity_tasks, public.old_client_activity_meetings,
  public.old_client_activity_calls from anon, authenticated;
revoke all on function public.old_link_client_portal_user(), public.old_fetch_client_portal_projects(),
  public.old_client_portal_can_access_project(uuid), public.old_client_portal_session_email(),
  public.old_client_portal_resolved_email() from public, anon, authenticated;
