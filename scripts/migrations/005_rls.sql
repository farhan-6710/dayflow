-- 005 — Row level security: the access contract
-- Owners reach their own rows. Clients reach shared projects and their activities only through
-- client_portal_can_access_project(), and write activities only as raised_by = 'client'.
-- auth.uid() is wrapped in (select ...) so Postgres evaluates it once per query, not per row.

-- 1. RLS on for every table.
alter table public.profiles enable row level security;
alter table public.user_settings enable row level security;
alter table public.clients enable row level security;
alter table public.client_conversation_messages enable row level security;
alter table public.projects enable row level security;
alter table public.project_reference_links enable row level security;
alter table public.notes enable row level security;
alter table public.note_reference_links enable row level security;
alter table public.tasks enable row level security;
alter table public.todos enable row level security;
alter table public.reminders enable row level security;
alter table public.notifications enable row level security;
alter table public.client_activity_tasks enable row level security;
alter table public.client_activity_meetings enable row level security;
alter table public.client_activity_calls enable row level security;
-- Settings are only for signed-in users (the anon role has no reason to touch them).
revoke all on public.user_settings from anon;

-- 2. Owners: the row's owner column is the signed-in user.
create policy "Users manage own profile" on public.profiles to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));
create policy "Users own their projects" on public.projects to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "Users own their project reference links" on public.project_reference_links to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "Users own their notes" on public.notes to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "Users own their note reference links" on public.note_reference_links to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "Users own their tasks" on public.tasks to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "Users own their todos" on public.todos to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "Users own their reminders" on public.reminders to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "Users own their notifications" on public.notifications to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "Workspace owners own their clients" on public.clients to authenticated
  using (owner_user_id = (select auth.uid())) with check (owner_user_id = (select auth.uid()));
create policy user_settings_select_own on public.user_settings for select to authenticated using (user_id = (select auth.uid()));
create policy user_settings_insert_own on public.user_settings for insert to authenticated with check (user_id = (select auth.uid()));
create policy user_settings_update_own on public.user_settings for update to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "Workspace owners manage client conversation messages" on public.client_conversation_messages to authenticated
  using (exists (select 1 from public.clients c where c.id = client_conversation_messages.client_id and c.owner_user_id = (select auth.uid())))
  with check (exists (select 1 from public.clients c where c.id = client_conversation_messages.client_id and c.owner_user_id = (select auth.uid())));

-- 3. Owners manage activities on projects they own.
create policy "Users manage client activity tasks on their projects" on public.client_activity_tasks to authenticated
  using (exists (select 1 from public.projects p where p.id = client_activity_tasks.project_id and p.user_id = (select auth.uid())))
  with check (exists (select 1 from public.projects p where p.id = client_activity_tasks.project_id and p.user_id = (select auth.uid())));
create policy "Users manage client activity meetings on their projects" on public.client_activity_meetings to authenticated
  using (exists (select 1 from public.projects p where p.id = client_activity_meetings.project_id and p.user_id = (select auth.uid())))
  with check (exists (select 1 from public.projects p where p.id = client_activity_meetings.project_id and p.user_id = (select auth.uid())));
create policy "Users manage client activity calls on their projects" on public.client_activity_calls to authenticated
  using (exists (select 1 from public.projects p where p.id = client_activity_calls.project_id and p.user_id = (select auth.uid())))
  with check (exists (select 1 from public.projects p where p.id = client_activity_calls.project_id and p.user_id = (select auth.uid())));

-- 4. Client portal: own client row, shared projects, and activities on them.
create policy "Clients read their own client profile" on public.clients for select to authenticated
  using (auth_user_id = (select auth.uid()));
create policy "Clients read their projects" on public.projects for select to authenticated
  using (public.client_portal_can_access_project(id));
create policy "Clients read activities on their projects" on public.client_activity_tasks for select to authenticated
  using (public.client_portal_can_access_project(project_id));
create policy "Clients insert activities on their projects" on public.client_activity_tasks for insert to authenticated
  with check (raised_by = 'client' and public.client_portal_can_access_project(project_id));
create policy "Clients update activities they raised" on public.client_activity_tasks for update to authenticated
  using (raised_by = 'client' and public.client_portal_can_access_project(project_id)) with check (raised_by = 'client');
create policy "Clients delete activities they raised" on public.client_activity_tasks for delete to authenticated
  using (raised_by = 'client' and public.client_portal_can_access_project(project_id));
create policy "Clients read meetings on their projects" on public.client_activity_meetings for select to authenticated
  using (public.client_portal_can_access_project(project_id));
create policy "Clients insert meetings on their projects" on public.client_activity_meetings for insert to authenticated
  with check (raised_by = 'client' and public.client_portal_can_access_project(project_id));
create policy "Clients update meetings they raised" on public.client_activity_meetings for update to authenticated
  using (raised_by = 'client' and public.client_portal_can_access_project(project_id)) with check (raised_by = 'client');
create policy "Clients delete meetings they raised" on public.client_activity_meetings for delete to authenticated
  using (raised_by = 'client' and public.client_portal_can_access_project(project_id));
create policy "Clients read calls on their projects" on public.client_activity_calls for select to authenticated
  using (public.client_portal_can_access_project(project_id));
create policy "Clients insert calls on their projects" on public.client_activity_calls for insert to authenticated
  with check (raised_by = 'client' and public.client_portal_can_access_project(project_id));
create policy "Clients update calls they raised" on public.client_activity_calls for update to authenticated
  using (raised_by = 'client' and public.client_portal_can_access_project(project_id)) with check (raised_by = 'client');
create policy "Clients delete calls they raised" on public.client_activity_calls for delete to authenticated
  using (raised_by = 'client' and public.client_portal_can_access_project(project_id));
