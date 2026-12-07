-- 003 — Triggers: updated_at on every table that has it, and a profile for every new sign-up

create function public.handle_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger set_profiles_updated_at before update on public.profiles for each row execute function public.handle_updated_at();
create trigger set_user_settings_updated_at before update on public.user_settings for each row execute function public.handle_updated_at();
create trigger set_clients_updated_at before update on public.clients for each row execute function public.handle_updated_at();
create trigger set_client_conversation_messages_updated_at before update on public.client_conversation_messages for each row execute function public.handle_updated_at();
create trigger set_projects_updated_at before update on public.projects for each row execute function public.handle_updated_at();
create trigger set_project_reference_links_updated_at before update on public.project_reference_links for each row execute function public.handle_updated_at();
create trigger set_notes_updated_at before update on public.notes for each row execute function public.handle_updated_at();
create trigger set_note_reference_links_updated_at before update on public.note_reference_links for each row execute function public.handle_updated_at();
create trigger set_tasks_updated_at before update on public.tasks for each row execute function public.handle_updated_at();
create trigger set_todos_updated_at before update on public.todos for each row execute function public.handle_updated_at();
create trigger set_reminders_updated_at before update on public.reminders for each row execute function public.handle_updated_at();
create trigger set_client_activity_tasks_updated_at before update on public.client_activity_tasks for each row execute function public.handle_updated_at();
create trigger set_client_activity_meetings_updated_at before update on public.client_activity_meetings for each row execute function public.handle_updated_at();
create trigger set_client_activity_calls_updated_at before update on public.client_activity_calls for each row execute function public.handle_updated_at();

-- Every new auth user gets a profile, named from Google or the email.
create function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, display_name, avatar_url)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', new.raw_user_meta_data->>'name', split_part(new.email, '@', 1)),
    new.raw_user_meta_data->>'avatar_url'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

create trigger on_auth_user_created after insert on auth.users for each row execute function public.handle_new_user();

-- Nobody calls the sign-up trigger function through the API.
revoke all on function public.handle_new_user() from public, anon, authenticated;
