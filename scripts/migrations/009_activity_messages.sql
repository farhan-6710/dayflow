-- The chat of a project, between its freelancer and its client. Only adds a table.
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

create index on public.df_activity_messages (project_id, created_at);

-- No policies on purpose: only the Express server reads and writes this table.
alter table public.df_activity_messages enable row level security;
