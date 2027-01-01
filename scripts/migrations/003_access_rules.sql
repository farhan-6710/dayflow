-- 003: who may read and change which rows (row level security).
-- The server decides access for the apps. These rules stop anyone who calls Supabase directly.

alter table public.df_profiles enable row level security;
alter table public.df_assistant_keys enable row level security; -- no policies on purpose: only the server uses it
alter table public.df_clients enable row level security;
alter table public.df_client_messages enable row level security;
alter table public.df_projects enable row level security;
alter table public.df_project_links enable row level security;
alter table public.df_notes enable row level security;
alter table public.df_note_links enable row level security;
alter table public.df_tasks enable row level security;
alter table public.df_todos enable row level security;
alter table public.df_reminders enable row level security;
alter table public.df_activity_tasks enable row level security;
alter table public.df_activity_meetings enable row level security;
alter table public.df_activity_messages enable row level security; -- no policies on purpose: only the server uses it

-- Users reach only their own rows. Without a "with check", "using" also checks new and changed rows.
create policy "Own rows" on public.df_profiles to authenticated using (id = (select auth.uid()));
create policy "Own rows" on public.df_clients to authenticated using (owner_user_id = (select auth.uid()));
create policy "Own rows" on public.df_todos to authenticated using (user_id = (select auth.uid()));
create policy "Own rows" on public.df_reminders to authenticated using (user_id = (select auth.uid()));

-- These rows also belong to a project, a note or a client. That one must be the user's own too.
create policy "Own rows" on public.df_projects to authenticated using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()) and (project_for is null or project_for in (select id from public.df_clients where owner_user_id = (select auth.uid()))));
create policy "Own rows" on public.df_project_links to authenticated using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()) and project_id in (select id from public.df_projects where user_id = (select auth.uid())));
create policy "Own rows" on public.df_notes to authenticated using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()) and (project_id is null or project_id in (select id from public.df_projects where user_id = (select auth.uid()))));
create policy "Own rows" on public.df_note_links to authenticated using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()) and note_id in (select id from public.df_notes where user_id = (select auth.uid())));
create policy "Own rows" on public.df_tasks to authenticated using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()) and (project_id is null or project_id in (select id from public.df_projects where user_id = (select auth.uid()))));

-- Messages and activities belong to whoever owns the client or the project.
create policy "Own clients" on public.df_client_messages to authenticated
  using (client_id in (select id from public.df_clients where owner_user_id = (select auth.uid())));
create policy "Own projects" on public.df_activity_tasks to authenticated
  using (project_id in (select id from public.df_projects where user_id = (select auth.uid())));
create policy "Own projects" on public.df_activity_meetings to authenticated
  using (project_id in (select id from public.df_projects where user_id = (select auth.uid())));

-- Clients read every activity on the projects shared with them, and change only the ones they raised.
create policy "Clients read" on public.df_activity_tasks for select to authenticated
  using (project_id in (select id from public.fetch_client_portal_projects()));
create policy "Clients change their own" on public.df_activity_tasks to authenticated
  using (raised_by = 'client' and project_id in (select id from public.fetch_client_portal_projects()));
create policy "Clients read" on public.df_activity_meetings for select to authenticated
  using (project_id in (select id from public.fetch_client_portal_projects()));
create policy "Clients change their own" on public.df_activity_meetings to authenticated
  using (raised_by = 'client' and project_id in (select id from public.fetch_client_portal_projects()));
