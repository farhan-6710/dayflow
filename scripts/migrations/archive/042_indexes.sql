-- Migration 042 — Foreign-key indexes in, redundant indexes out
-- Rule: every foreign key has an index whose first column is that key, and no index exists
-- that a wider one with the same leading columns already covers. Tables are small, so plain
-- (non-concurrent) index builds finish instantly.
-- reminder_occurrences.user_id is left unindexed on purpose: that table is dropped in 045.

begin;

-- 1. Missing foreign-key indexes.
create index if not exists project_reference_links_project_id_idx on public.project_reference_links (project_id);
create index if not exists project_reference_links_user_id_idx on public.project_reference_links (user_id);
create index if not exists note_reference_links_user_id_idx on public.note_reference_links (user_id);
create index if not exists client_conversation_messages_client_id_idx on public.client_conversation_messages (client_id);
create index if not exists client_conversation_messages_author_user_id_idx on public.client_conversation_messages (author_user_id);
create index if not exists client_conversation_messages_author_client_id_idx on public.client_conversation_messages (author_client_id);

-- 2. Redundant: a wider index starting with the same column(s) already exists.
drop index if exists public.notes_project_id_idx;        -- notes_project_id_sort_order_idx
drop index if exists public.projects_user_id_idx;        -- projects_user_id_sort_order_idx
drop index if exists public.tasks_user_id_idx;           -- tasks_user_due_sort_idx
drop index if exists public.todos_user_id_idx;           -- todos_user_id_status_sort_order_idx
drop index if exists public.todos_user_id_status_idx;    -- todos_user_id_status_sort_order_idx

-- 3. Not needed: every tasks query is per user, served by tasks_user_due_sort_idx;
--    clients_is_active_idx was never used, and clients_owner_user_id_idx covers the owner key.
drop index if exists public.tasks_due_date_idx;
drop index if exists public.clients_is_active_idx;

commit;
