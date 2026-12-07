-- 043 — Bring the live database to the clean baseline (scripts/migrations/001–004)
-- For the LIVE database only: it was built by archive/001–042. A new database runs 001–004 instead.
-- After this, the live schema should match a fresh build of 001–004 (column order aside).
-- Take a fresh backup first: rows were added after the 2026-12-07 backup.

begin;

-- 1. Drop what no app uses (owner decision, 2026-12-07). Their policies, indexes and keys go with them.
drop table public.reminder_occurrences;
drop table public.expo_push_tokens;
alter table public.clients drop column portal_enabled;
alter table public.reminders drop column status, drop column category;

-- 2. Names left over from old columns, so they match the baseline.
alter table public.clients rename constraint clients_user_id_fkey to clients_owner_user_id_fkey;
alter table public.client_conversation_messages
  rename constraint client_conversation_messages_author_admin_id_fkey to client_conversation_messages_author_user_id_fkey;
alter trigger user_settings_updated_at on public.user_settings rename to set_user_settings_updated_at;

-- 3. user_settings points at profiles like every other table (every user_settings row has a profile).
alter table public.user_settings drop constraint user_settings_user_id_fkey;
alter table public.user_settings
  add constraint user_settings_user_id_fkey foreign key (user_id) references public.profiles (id) on delete cascade;

-- 4. Functions: fixed search_path for the trigger helper; portal functions as in 003.
alter function public.handle_updated_at() set search_path = '';

-- The signed-in user's email, lower-case: from the session token, else from auth.users.
create or replace function public.client_portal_resolved_email() returns text
language plpgsql stable security definer set search_path = public as $$
declare
  v_email text := nullif(lower(trim(coalesce(auth.jwt() ->> 'email', ''))), '');
begin
  if v_email is not null or auth.uid() is null then
    return v_email;
  end if;
  select lower(trim(coalesce(u.email, u.raw_user_meta_data ->> 'email', u.raw_app_meta_data ->> 'email')))
  into v_email from auth.users u where u.id = auth.uid();
  return nullif(v_email, '');
end;
$$;

-- True when the signed-in client may see this project (used by RLS).
create or replace function public.client_portal_can_access_project(p_project_id uuid) returns boolean
language plpgsql stable security definer set search_path = public as $$
declare
  v_email text := public.client_portal_resolved_email();
begin
  if auth.uid() is null or p_project_id is null then
    return false;
  end if;
  return exists (
    select 1 from public.projects p
    join public.clients c on c.id = p.project_for
    where p.id = p_project_id and c.is_active and c.email is not null
      and (c.auth_user_id = auth.uid() or lower(trim(c.email)) = v_email)
  );
end;
$$;

-- Active projects shared with the signed-in client.
create or replace function public.fetch_client_portal_projects()
returns table (id uuid, user_id uuid, name text, color_hex text, is_active boolean, project_for uuid,
               created_at timestamptz, updated_at timestamptz)
language sql stable security definer set search_path = public as $$
  select p.id, p.user_id, p.name, p.color_hex, p.is_active, p.project_for, p.created_at, p.updated_at
  from public.projects p
  join public.clients c on c.id = p.project_for
  where p.is_active and c.is_active and c.email is not null
    and lower(trim(c.email)) = public.client_portal_resolved_email()
  order by p.name;
$$;

-- Links the signed-in user to their client row (by email) on first portal sign-in; returns that row.
create or replace function public.link_client_portal_user() returns json
language plpgsql security definer set search_path = public as $$
declare
  v_email text := public.client_portal_resolved_email();
  v_client public.clients%rowtype;
begin
  if auth.uid() is null or v_email is null then
    return null;
  end if;
  select * into v_client from public.clients c
  where c.auth_user_id = auth.uid() and c.is_active and c.email is not null limit 1;
  if not found then
    update public.clients c set auth_user_id = auth.uid()
    where c.id = (
      select c2.id from public.clients c2
      where c2.auth_user_id is null and c2.is_active and lower(trim(c2.email)) = v_email
      order by c2.created_at limit 1
    )
    returning * into v_client;
  end if;
  return case when v_client.id is null then null else row_to_json(v_client) end;
end;
$$;

-- Only signed-in users call the portal functions; nobody calls the trigger function through the API.
revoke all on function public.handle_new_user() from public, anon, authenticated;
revoke all on function public.client_portal_resolved_email() from public, anon;
revoke all on function public.client_portal_session_email() from public, anon;
revoke all on function public.client_portal_can_access_project(uuid) from public, anon;
revoke all on function public.fetch_client_portal_projects() from public, anon;
revoke all on function public.link_client_portal_user() from public, anon;
grant execute on function public.client_portal_resolved_email() to authenticated;
grant execute on function public.client_portal_session_email() to authenticated;
grant execute on function public.client_portal_can_access_project(uuid) to authenticated;
grant execute on function public.fetch_client_portal_projects() to authenticated;
grant execute on function public.link_client_portal_user() to authenticated;

-- 5. RLS: auth.uid() evaluated once per query. Same policies, same meaning.
alter policy "Users manage own profile" on public.profiles
  using (id = (select auth.uid())) with check (id = (select auth.uid()));
alter policy "Users own their projects" on public.projects
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
alter policy "Users own their project reference links" on public.project_reference_links
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
alter policy "Users own their notes" on public.notes
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
alter policy "Users own their note reference links" on public.note_reference_links
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
alter policy "Users own their tasks" on public.tasks
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
alter policy "Users own their todos" on public.todos
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
alter policy "Users own their reminders" on public.reminders
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
alter policy "Users own their notifications" on public.notifications
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
alter policy "Workspace owners own their clients" on public.clients
  using (owner_user_id = (select auth.uid())) with check (owner_user_id = (select auth.uid()));
alter policy user_settings_select_own on public.user_settings using (user_id = (select auth.uid()));
alter policy user_settings_insert_own on public.user_settings with check (user_id = (select auth.uid()));
alter policy user_settings_update_own on public.user_settings
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
alter policy "Workspace owners manage client conversation messages" on public.client_conversation_messages
  using (exists (select 1 from public.clients c where c.id = client_conversation_messages.client_id and c.owner_user_id = (select auth.uid())))
  with check (exists (select 1 from public.clients c where c.id = client_conversation_messages.client_id and c.owner_user_id = (select auth.uid())));
alter policy "Users manage client activity tasks on their projects" on public.client_activity_tasks
  using (exists (select 1 from public.projects p where p.id = client_activity_tasks.project_id and p.user_id = (select auth.uid())))
  with check (exists (select 1 from public.projects p where p.id = client_activity_tasks.project_id and p.user_id = (select auth.uid())));
alter policy "Users manage client activity meetings on their projects" on public.client_activity_meetings
  using (exists (select 1 from public.projects p where p.id = client_activity_meetings.project_id and p.user_id = (select auth.uid())))
  with check (exists (select 1 from public.projects p where p.id = client_activity_meetings.project_id and p.user_id = (select auth.uid())));
alter policy "Users manage client activity calls on their projects" on public.client_activity_calls
  using (exists (select 1 from public.projects p where p.id = client_activity_calls.project_id and p.user_id = (select auth.uid())))
  with check (exists (select 1 from public.projects p where p.id = client_activity_calls.project_id and p.user_id = (select auth.uid())));
alter policy "Clients read their own client profile" on public.clients
  using (auth_user_id = (select auth.uid()));

commit;
