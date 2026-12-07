-- 001 — Accounts, clients, projects and notes: tables, checks, foreign keys and indexes
-- Baseline for the DayFlow database (2026-12-07). The old chain lives in archive/ (001–043).
-- Every owner column points at profiles(id) and cascades on delete. Times are display text ("10:00 AM").

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text,
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.user_settings (
  user_id uuid primary key references public.profiles (id) on delete cascade,
  page_transitions boolean not null default true,
  in_app_reminders boolean not null default true,
  email_updates boolean not null default true,
  desktop_alerts boolean not null default true,
  weekly_digest boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- A client of the workspace owner. auth_user_id is set when the client signs in to the portal.
create table public.clients (
  id uuid primary key default gen_random_uuid(),
  owner_user_id uuid not null references public.profiles (id) on delete cascade,
  company_name text not null,
  client_name text,
  email text,
  mobile_number text,
  secondary_contact_name text,
  secondary_contact_number text,
  website_url text,
  is_active boolean not null default true,
  auth_user_id uuid references auth.users (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.client_conversation_messages (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references public.clients (id) on delete cascade,
  author_user_id uuid references public.profiles (id) on delete restrict,
  author_client_id uuid references public.clients (id) on delete restrict,
  body text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  -- Exactly one author: the owner or the client.
  constraint client_conversation_messages_author_check check ((author_user_id is null) <> (author_client_id is null))
);

-- project_for: null = personal project, a client id = client project.
create table public.projects (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  project_for uuid references public.clients (id) on delete set null,
  name text not null,
  color_hex text not null default '#028595',
  is_active boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.project_reference_links (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  url text not null,
  label text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.notes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  project_id uuid references public.projects (id) on delete cascade,
  title text not null,
  body text,
  category text check (category in ('general', 'meeting', 'research', 'decision', 'reference')),
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.note_reference_links (
  id uuid primary key default gen_random_uuid(),
  note_id uuid not null references public.notes (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  url text not null,
  label text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Indexes: every foreign key, plus the list orders the app reads.
create index clients_owner_user_id_idx on public.clients (owner_user_id);
create unique index clients_auth_user_id_unique on public.clients (auth_user_id) where auth_user_id is not null;
create unique index clients_owner_email_unique on public.clients (owner_user_id, lower(trim(email))) where email is not null;
create index client_conversation_messages_client_id_idx on public.client_conversation_messages (client_id);
create index client_conversation_messages_author_user_id_idx on public.client_conversation_messages (author_user_id);
create index client_conversation_messages_author_client_id_idx on public.client_conversation_messages (author_client_id);
create index projects_user_id_sort_order_idx on public.projects (user_id, sort_order);
create index projects_project_for_idx on public.projects (project_for);
create index project_reference_links_project_id_idx on public.project_reference_links (project_id);
create index project_reference_links_user_id_idx on public.project_reference_links (user_id);
create index notes_user_id_idx on public.notes (user_id);
create index notes_project_id_sort_order_idx on public.notes (project_id, sort_order);
create index note_reference_links_note_id_idx on public.note_reference_links (note_id);
create index note_reference_links_user_id_idx on public.note_reference_links (user_id);
