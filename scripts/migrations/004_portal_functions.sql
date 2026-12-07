-- 004 — Client portal functions and who may call them
-- Clients never own projects. They reach shared ones only through these security-definer functions,
-- matched on the signed-in email. Only signed-in users may call them.

-- The signed-in user's email, lower-case: from the session token, else from auth.users.
create function public.client_portal_resolved_email() returns text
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

create function public.client_portal_session_email() returns text
language sql stable security definer set search_path = public as $$
  select public.client_portal_resolved_email();
$$;

-- True when the signed-in client may see this project (used by RLS).
create function public.client_portal_can_access_project(p_project_id uuid) returns boolean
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
create function public.fetch_client_portal_projects()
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
create function public.link_client_portal_user() returns json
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

revoke all on function public.client_portal_resolved_email(), public.client_portal_session_email(),
  public.client_portal_can_access_project(uuid), public.fetch_client_portal_projects(), public.link_client_portal_user()
  from public, anon;
grant execute on function public.client_portal_resolved_email(), public.client_portal_session_email(),
  public.client_portal_can_access_project(uuid), public.fetch_client_portal_projects(), public.link_client_portal_user()
  to authenticated;
