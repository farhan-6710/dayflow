-- 001: every table of DayFlow, with its indexes.
-- Times are display text ("10:00 AM"). Deleting a user deletes everything they own.

-- 1. Accounts and clients

-- One row per user, with their settings.
create table public.df_profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text,
  avatar_url text,
  page_transitions boolean not null default false,
  in_app_reminders boolean not null default true,
  email_updates boolean not null default true,
  desktop_alerts boolean not null default true,
  weekly_digest boolean not null default false
);

-- A freelancer's client. portal_enabled is the "Portal access" switch.
-- Every client has at least one project (the server keeps it so).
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
  color_hex text not null default '#2e2e2e',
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
  color_hex text not null default '#2563eb',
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

-- project_id gives the task's client. Null for a personal task, also after its project is deleted.
create table public.df_tasks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.df_profiles (id) on delete cascade,
  project_id uuid references public.df_projects (id) on delete set null,
  title text not null,
  description text,
  status text not null default 'todo' check (status in ('todo', 'in_progress', 'done', 'overdue')),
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

-- A reminder repeats on days_of_week, or rings once on remind_on. Then days_of_week is empty.
create table public.df_reminders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.df_profiles (id) on delete cascade,
  title text not null,
  description text,
  reminder_time text not null,
  days_of_week text[] not null default '{}',
  remind_on date,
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
  meet_link text, -- the Google Meet link of an online meeting
  created_at timestamptz not null default now()
);

-- The chat of a project, between its freelancer and its client.
-- `raised_by` says which side wrote the message, as in the other activity tables. There are two people, so
-- each side has its own column for its one reaction (an emoji, or null).
create table public.df_activity_messages (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.df_projects (id) on delete cascade,
  raised_by text not null check (raised_by in ('workspace', 'client')),
  body text not null check (char_length(body) between 1 and 4000),
  workspace_reaction text check (char_length(workspace_reaction) <= 16),
  client_reaction text check (char_length(client_reaction) <= 16),
  edited_at timestamptz,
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
create index on public.df_activity_messages (project_id, created_at);
