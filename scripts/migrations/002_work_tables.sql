-- 002 — Tasks, todos, reminders, notifications and client activities
-- Same rules as 001. raised_by says who created a client activity: the workspace owner or the client.

create table public.tasks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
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

create table public.todos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  title text not null,
  description text,
  status text not null default 'pending' check (status in ('pending', 'completed')),
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.reminders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  title text not null,
  description text,
  reminder_time text not null,
  days_of_week text[] not null default '{}' check (days_of_week <@ array['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun']),
  is_disabled boolean not null default false,
  disabled_until date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  notification_type text not null check (notification_type in ('reminder', 'task')),
  title text not null,
  message text not null,
  status text not null default 'unread' check (status in ('unread', 'read')),
  related_id uuid,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.client_activity_tasks (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects (id) on delete cascade,
  title text not null,
  description text,
  priority text not null check (priority in ('low', 'medium', 'high')),
  status text not null default 'pending' check (status in ('pending', 'in_progress', 'completed')),
  eta_date date not null,
  eta_time text not null,
  raised_by text not null default 'workspace' check (raised_by in ('workspace', 'client')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.client_activity_meetings (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects (id) on delete cascade,
  title text not null,
  description text,
  status text not null default 'pending' check (status in ('pending', 'in_progress', 'completed')),
  from_date date not null,
  from_time text not null,
  to_date date not null,
  to_time text not null,
  venue text not null check (venue in ('client_location', 'in_office', 'online')),
  raised_by text not null default 'workspace' check (raised_by in ('workspace', 'client')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.client_activity_calls (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects (id) on delete cascade,
  title text not null,
  description text,
  status text not null default 'pending' check (status in ('pending', 'in_progress', 'completed')),
  start_date date not null,
  start_time text not null,
  duration_minutes integer not null check (duration_minutes > 0),
  raised_by text not null default 'workspace' check (raised_by in ('workspace', 'client')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Indexes: every foreign key, plus the list orders the app reads.
create index tasks_user_due_sort_idx on public.tasks (user_id, due_date, sort_order);
create index todos_user_id_status_sort_order_idx on public.todos (user_id, status, sort_order);
create index reminders_user_id_idx on public.reminders (user_id);
create index notifications_user_status_created_idx on public.notifications (user_id, status, created_at desc);
create index client_activity_tasks_project_id_idx on public.client_activity_tasks (project_id);
create index client_activity_meetings_project_id_idx on public.client_activity_meetings (project_id);
create index client_activity_calls_project_id_idx on public.client_activity_calls (project_id);
