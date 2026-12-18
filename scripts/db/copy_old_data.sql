-- Copies every row from the old_ tables into the new df_ tables. Run once, right after migrations 007 and 008.
-- It is one transaction: if anything fails, nothing is copied. A second run fails on the existing ids and changes nothing.
-- Ids and dates stay the same. The old_ tables are only read.

begin;

-- Profiles, with the settings of users who saved any. Everyone else gets the defaults.
-- Someone who signed up after 008 already has a profile, so that one is skipped.
insert into public.df_profiles (id, display_name, avatar_url, page_transitions, in_app_reminders, email_updates, desktop_alerts, weekly_digest)
select p.id, p.display_name, p.avatar_url, coalesce(s.page_transitions, true), coalesce(s.in_app_reminders, true),
  coalesce(s.email_updates, true), coalesce(s.desktop_alerts, true), coalesce(s.weekly_digest, false)
from public.old_profiles p
left join public.old_user_settings s on s.user_id = p.id
on conflict (id) do nothing;

-- Clients. Emails become lower-case and empty ones null. Clients who already use the portal keep their access.
insert into public.df_clients (id, owner_user_id, company_name, client_name, email, mobile_number, secondary_contact_name,
  secondary_contact_number, website_url, is_active, portal_enabled, auth_user_id, created_at, updated_at)
select id, owner_user_id, company_name, client_name, nullif(lower(trim(email)), ''), mobile_number, secondary_contact_name,
  secondary_contact_number, website_url, is_active, auth_user_id is not null, auth_user_id, created_at, updated_at
from public.old_clients;

insert into public.df_client_messages (id, client_id, body, created_at, updated_at)
select id, client_id, body, created_at, updated_at from public.old_client_conversation_messages;

insert into public.df_projects (id, user_id, project_for, name, color_hex, is_active, sort_order, created_at, updated_at)
select id, user_id, project_for, name, color_hex, is_active, sort_order, created_at, updated_at from public.old_projects;

insert into public.df_project_links (id, user_id, project_id, url, label, created_at)
select id, user_id, project_id, url, label, created_at from public.old_project_reference_links;

insert into public.df_notes (id, user_id, project_id, title, body, category, sort_order, created_at, updated_at)
select id, user_id, project_id, title, body, category, sort_order, created_at, updated_at from public.old_notes;

insert into public.df_note_links (id, user_id, note_id, url, label, created_at)
select id, user_id, note_id, url, label, created_at from public.old_note_reference_links;

insert into public.df_tasks (id, user_id, title, description, status, priority, due_date, due_time, sort_order, created_at, updated_at)
select id, user_id, title, description, status, priority, due_date, due_time, sort_order, created_at, updated_at from public.old_tasks;

insert into public.df_todos (id, user_id, title, description, status, sort_order, created_at)
select id, user_id, title, description, status, sort_order, created_at from public.old_todos;

insert into public.df_reminders (id, user_id, title, description, reminder_time, days_of_week, is_disabled, disabled_until, created_at)
select id, user_id, title, description, reminder_time, days_of_week, is_disabled, disabled_until, created_at from public.old_reminders;

insert into public.df_notifications (id, user_id, notification_type, title, message, status, related_id, created_at)
select id, user_id, notification_type, title, message, status, related_id, created_at from public.old_notifications;

insert into public.df_activity_tasks (id, project_id, raised_by, title, description, priority, status, eta_date, eta_time, created_at)
select id, project_id, raised_by, title, description, priority, status, eta_date, eta_time, created_at from public.old_client_activity_tasks;

insert into public.df_activity_meetings (id, project_id, raised_by, title, description, status, from_date, from_time, to_date, to_time, venue, created_at)
select id, project_id, raised_by, title, description, status, from_date, from_time, to_date, to_time, venue, created_at from public.old_client_activity_meetings;

insert into public.df_activity_calls (id, project_id, raised_by, title, description, status, start_date, start_time, duration_minutes, created_at)
select id, project_id, raised_by, title, description, status, start_date, start_time, duration_minutes, created_at from public.old_client_activity_calls;

commit;

-- Check: both numbers must be the same on every line.
select 'profiles' as data, (select count(*) from public.old_profiles) as old_rows, (select count(*) from public.df_profiles) as new_rows
union all select 'clients', (select count(*) from public.old_clients), (select count(*) from public.df_clients)
union all select 'client messages', (select count(*) from public.old_client_conversation_messages), (select count(*) from public.df_client_messages)
union all select 'projects', (select count(*) from public.old_projects), (select count(*) from public.df_projects)
union all select 'project links', (select count(*) from public.old_project_reference_links), (select count(*) from public.df_project_links)
union all select 'notes', (select count(*) from public.old_notes), (select count(*) from public.df_notes)
union all select 'note links', (select count(*) from public.old_note_reference_links), (select count(*) from public.df_note_links)
union all select 'tasks', (select count(*) from public.old_tasks), (select count(*) from public.df_tasks)
union all select 'todos', (select count(*) from public.old_todos), (select count(*) from public.df_todos)
union all select 'reminders', (select count(*) from public.old_reminders), (select count(*) from public.df_reminders)
union all select 'notifications', (select count(*) from public.old_notifications), (select count(*) from public.df_notifications)
union all select 'activity tasks', (select count(*) from public.old_client_activity_tasks), (select count(*) from public.df_activity_tasks)
union all select 'activity meetings', (select count(*) from public.old_client_activity_meetings), (select count(*) from public.df_activity_meetings)
union all select 'activity calls', (select count(*) from public.old_client_activity_calls), (select count(*) from public.df_activity_calls);
