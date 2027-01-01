-- 002: what the database does by itself (triggers), and the two client portal functions.

-- 1. Triggers

-- Sets updated_at on every change.
create function public.handle_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- updated_at, only where the app shows or uses it.
create trigger set_updated_at before update on public.df_clients for each row execute function public.handle_updated_at();
create trigger set_updated_at before update on public.df_client_messages for each row execute function public.handle_updated_at();
create trigger set_updated_at before update on public.df_projects for each row execute function public.handle_updated_at();
create trigger set_updated_at before update on public.df_notes for each row execute function public.handle_updated_at();
create trigger set_updated_at before update on public.df_tasks for each row execute function public.handle_updated_at();

-- Every new user gets a profile, named from Google or the email.
create function public.handle_new_user() returns trigger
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

create trigger on_auth_user_created after insert on auth.users for each row execute function public.handle_new_user();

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

-- 2. Client portal functions. They read across owners, so they run with full rights and check the user themselves.

-- Connects the signed-in user to every client that has their confirmed email and the switch on.
-- Nobody becomes their own client. Returns true when this user is someone's client.
create function public.link_client_portal_user() returns boolean
language plpgsql security definer set search_path = public as $$
begin
  update public.df_clients c set auth_user_id = auth.uid()
  from auth.users u
  where u.id = auth.uid() and u.email_confirmed_at is not null and lower(u.email) = c.email
    and c.owner_user_id <> u.id and c.auth_user_id is null and c.is_active and c.portal_enabled;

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

-- Only signed-in users may call the two portal functions, and nobody calls the trigger functions.
revoke all on function public.link_client_portal_user(), public.fetch_client_portal_projects(),
  public.protect_client_login(), public.handle_new_user() from public, anon, authenticated;
grant execute on function public.link_client_portal_user(), public.fetch_client_portal_projects() to authenticated;
