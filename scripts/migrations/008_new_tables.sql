-- 008 — The new DayFlow database: 14 small tables with the prefix df_, and the client portal rules
-- Run right after 007. Times are display text ("10:00 AM"). Deleting a user deletes everything they own.

-- 1. Accounts and clients

-- One row per user, with their settings.
create table public.df_profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text,
  avatar_url text,
  page_transitions boolean not null default true,
  in_app_reminders boolean not null default true,
  email_updates boolean not null default true,
  desktop_alerts boolean not null default true,
  weekly_digest boolean not null default false
);

-- A freelancer's client. portal_enabled is the "Portal access" switch.
-- auth_user_id is the client's own login, set on their first visit.
create table public.df_clients (
  id uuid primary key default gen_random_uuid(),
  owner_user_id uuid not null references public.df_profiles (id) on delete cascade,
  company_name text not null,
  client_name text,
  email text check (email = lower(trim(email))),
  mobile_number text,
  secondary_contact_name text,
  secondary_contact_number text,
  website_url text,
  is_active boolean not null default true,
  portal_enabled boolean not null default false,
  auth_user_id uuid references public.df_profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (owner_user_id, email)
);

-- The freelancer's messages on the client's page.
create table public.df_client_messages (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references public.df_clients (id) on delete cascade,
  body text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. Projects and notes

-- project_for: null = personal project, a client id = client project.
create table public.df_projects (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.df_profiles (id) on delete cascade,
  project_for uuid references public.df_clients (id) on delete set null,
  name text not null,
  color_hex text not null default '#028595',
  is_active boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.df_project_links (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.df_profiles (id) on delete cascade,
  project_id uuid not null references public.df_projects (id) on delete cascade,
  url text not null,
  label text,
  created_at timestamptz not null default now()
);

create table public.df_notes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.df_profiles (id) on delete cascade,
  project_id uuid references public.df_projects (id) on delete cascade,
  title text not null,
  body text,
  category text check (category in ('general', 'meeting', 'research', 'decision', 'reference')),
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.df_note_links (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.df_profiles (id) on delete cascade,
  note_id uuid not null references public.df_notes (id) on delete cascade,
  url text not null,
  label text,
  created_at timestamptz not null default now()
);

-- 3. The freelancer's own work

create table public.df_tasks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.df_profiles (id) on delete cascade,
  title text not null,
  description text,
  status text not null default 'todo' check (status in ('todo', 'in_progress', 'done', 'missed')),
  priority text not null default 'medium' check (priority in ('low', 'medium', 'high')),
  due_date date,
  due_time text,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.df_todos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.df_profiles (id) on delete cascade,
  title text not null,
  description text,
  status text not null default 'pending' check (status in ('pending', 'completed')),
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

create table public.df_reminders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.df_profiles (id) on delete cascade,
  title text not null,
  description text,
  reminder_time text not null,
  days_of_week text[] not null default '{}',
  is_disabled boolean not null default false,
  disabled_until date,
  created_at timestamptz not null default now()
);

-- related_id is the reminder it came from, so one reminder alerts only once a day.
create table public.df_notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.df_profiles (id) on delete cascade,
  notification_type text not null check (notification_type in ('reminder', 'task')),
  title text not null,
  message text not null,
  status text not null default 'unread' check (status in ('unread', 'read')),
  related_id uuid,
  created_at timestamptz not null default now()
);

-- 4. Client activities. raised_by says who created it: the freelancer ('workspace') or the client.

create table public.df_activity_tasks (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.df_projects (id) on delete cascade,
  raised_by text not null default 'workspace' check (raised_by in ('workspace', 'client')),
  title text not null,
  description text,
  priority text not null check (priority in ('low', 'medium', 'high')),
  status text not null default 'pending' check (status in ('pending', 'in_progress', 'completed')),
  eta_date date not null,
  eta_time text not null,
  created_at timestamptz not null default now()
);

create table public.df_activity_meetings (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.df_projects (id) on delete cascade,
  raised_by text not null default 'workspace' check (raised_by in ('workspace', 'client')),
  title text not null,
  description text,
  status text not null default 'pending' check (status in ('pending', 'in_progress', 'completed')),
  from_date date not null,
  from_time text not null,
  to_date date not null,
  to_time text not null,
  venue text not null check (venue in ('client_location', 'in_office', 'online')),
  created_at timestamptz not null default now()
);

create table public.df_activity_calls (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.df_projects (id) on delete cascade,
  raised_by text not null default 'workspace' check (raised_by in ('workspace', 'client')),
  title text not null,
  description text,
  status text not null default 'pending' check (status in ('pending', 'in_progress', 'completed')),
  start_date date not null,
  start_time text not null,
  duration_minutes integer not null,
  created_at timestamptz not null default now()
);

-- 5. Indexes: only the columns the app looks rows up by.
-- df_clients needs none for its owner: unique (owner_user_id, email) already covers it.
create index on public.df_clients (auth_user_id);
create index on public.df_client_messages (client_id);
create index on public.df_projects (user_id);
create index on public.df_projects (project_for);
create index on public.df_project_links (project_id);
create index on public.df_notes (user_id);
create index on public.df_notes (project_id);
create index on public.df_note_links (note_id);
create index on public.df_tasks (user_id, due_date);
create index on public.df_todos (user_id);
create index on public.df_reminders (user_id);
create index on public.df_notifications (user_id);
create index on public.df_activity_tasks (project_id);
create index on public.df_activity_meetings (project_id);
create index on public.df_activity_calls (project_id);

-- 6. Triggers

-- updated_at, only where the app shows or uses it. handle_updated_at() is from 003.
create trigger set_updated_at before update on public.df_clients for each row execute function public.handle_updated_at();
create trigger set_updated_at before update on public.df_client_messages for each row execute function public.handle_updated_at();
create trigger set_updated_at before update on public.df_projects for each row execute function public.handle_updated_at();
create trigger set_updated_at before update on public.df_notes for each row execute function public.handle_updated_at();
create trigger set_updated_at before update on public.df_tasks for each row execute function public.handle_updated_at();

-- Every new user gets a profile. The sign-up trigger from 003 already calls this function.
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.df_profiles (id, display_name, avatar_url)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', new.raw_user_meta_data->>'name', split_part(new.email, '@', 1)),
    new.raw_user_meta_data->>'avatar_url'
  );
  return new;
end;
$$;

-- Keeps the client's login safe. "authenticated" means the change comes from the app or the API.
create function public.protect_client_login() returns trigger
language plpgsql set search_path = '' as $$
begin
  -- A new client has no login yet.
  if tg_op = 'INSERT' then
    if current_user = 'authenticated' then
      new.auth_user_id = null;
    end if;
    return new;
  end if;

  -- The app can never choose the login. Only link_client_portal_user() below sets it.
  if current_user = 'authenticated' then
    new.auth_user_id = old.auth_user_id;
  end if;

  -- The email was changed or removed: disconnect the login and turn the switch off.
  if new.email is distinct from old.email then
    new.auth_user_id = null;
    new.portal_enabled = false;
  end if;
  return new;
end;
$$;

create trigger protect_login before insert or update on public.df_clients
  for each row execute function public.protect_client_login();

-- 7. Client portal functions. They read across owners, so they run with full rights and check the user themselves.

-- Connects the signed-in user to every client that has their confirmed email and the switch on.
-- Returns true when this user is someone's client.
create function public.link_client_portal_user() returns boolean
language plpgsql security definer set search_path = public as $$
begin
  update public.df_clients c set auth_user_id = auth.uid()
  from auth.users u
  where u.id = auth.uid() and u.email_confirmed_at is not null and lower(u.email) = c.email
    and c.auth_user_id is null and c.is_active and c.portal_enabled;

  return exists (
    select 1 from public.df_clients c
    where c.auth_user_id = auth.uid() and c.is_active and c.portal_enabled
  );
end;
$$;

-- The projects the signed-in client may see, with the freelancer's name. This is the only rule for portal access.
-- The client must belong to the project's owner, so nobody can add a project to another freelancer's client.
create function public.fetch_client_portal_projects()
returns table (id uuid, name text, color_hex text, provider_name text)
language sql stable security definer set search_path = public as $$
  select p.id, p.name, p.color_hex, f.display_name
  from public.df_projects p
  join public.df_clients c on c.id = p.project_for and c.owner_user_id = p.user_id
  join public.df_profiles f on f.id = p.user_id
  where c.auth_user_id = auth.uid() and c.portal_enabled and c.is_active and p.is_active
  order by p.name;
$$;

-- Only signed-in users may call the two portal functions, and nobody calls the trigger function.
revoke all on function public.link_client_portal_user(), public.fetch_client_portal_projects(),
  public.protect_client_login() from public, anon, authenticated;
grant execute on function public.link_client_portal_user(), public.fetch_client_portal_projects() to authenticated;

-- 8. Row level security: who may read and change which rows

alter table public.df_profiles enable row level security;
alter table public.df_clients enable row level security;
alter table public.df_client_messages enable row level security;
alter table public.df_projects enable row level security;
alter table public.df_project_links enable row level security;
alter table public.df_notes enable row level security;
alter table public.df_note_links enable row level security;
alter table public.df_tasks enable row level security;
alter table public.df_todos enable row level security;
alter table public.df_reminders enable row level security;
alter table public.df_notifications enable row level security;
alter table public.df_activity_tasks enable row level security;
alter table public.df_activity_meetings enable row level security;
alter table public.df_activity_calls enable row level security;

-- Users reach only their own rows. "using" also checks new and changed rows.
create policy "Own rows" on public.df_profiles to authenticated using (id = (select auth.uid()));
create policy "Own rows" on public.df_clients to authenticated using (owner_user_id = (select auth.uid()));
create policy "Own rows" on public.df_projects to authenticated using (user_id = (select auth.uid()));
create policy "Own rows" on public.df_project_links to authenticated using (user_id = (select auth.uid()));
create policy "Own rows" on public.df_notes to authenticated using (user_id = (select auth.uid()));
create policy "Own rows" on public.df_note_links to authenticated using (user_id = (select auth.uid()));
create policy "Own rows" on public.df_tasks to authenticated using (user_id = (select auth.uid()));
create policy "Own rows" on public.df_todos to authenticated using (user_id = (select auth.uid()));
create policy "Own rows" on public.df_reminders to authenticated using (user_id = (select auth.uid()));
create policy "Own rows" on public.df_notifications to authenticated using (user_id = (select auth.uid()));

-- Messages and activities belong to whoever owns the client or the project.
create policy "Own clients" on public.df_client_messages to authenticated
  using (client_id in (select id from public.df_clients where owner_user_id = (select auth.uid())));
create policy "Own projects" on public.df_activity_tasks to authenticated
  using (project_id in (select id from public.df_projects where user_id = (select auth.uid())));
create policy "Own projects" on public.df_activity_meetings to authenticated
  using (project_id in (select id from public.df_projects where user_id = (select auth.uid())));
create policy "Own projects" on public.df_activity_calls to authenticated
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
create policy "Clients read" on public.df_activity_calls for select to authenticated
  using (project_id in (select id from public.fetch_client_portal_projects()));
create policy "Clients change their own" on public.df_activity_calls to authenticated
  using (raised_by = 'client' and project_id in (select id from public.fetch_client_portal_projects()));
