-- Migration 041 — Apply the pending intent of 038 and 039
-- 038 and 039 were written but never applied to the live database (checked 2026-12-07).
-- Backup taken first: ~/my-work/backups/dayflow/2026-12-07/ (see docs/DATABASE.md#backups).
-- The web app never reads profiles.theme_preference, and it already writes null categories.

begin;

-- 1. handle_new_user() still inserts theme_preference; redefine it first, or new sign-ups fail.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, display_name, avatar_url)
  values (
    new.id,
    coalesce(
      new.raw_user_meta_data->>'full_name',
      new.raw_user_meta_data->>'name',
      split_part(new.email, '@', 1)
    ),
    new.raw_user_meta_data->>'avatar_url'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

-- 2. Theme follows the device and is kept in the browser, not per user.
alter table public.profiles drop column if exists theme_preference;

-- 3. A note may have no category.
alter table public.notes alter column category drop not null;
alter table public.notes alter column category drop default;
alter table public.notes drop constraint if exists notes_category_check;
alter table public.notes add constraint notes_category_check
  check (category is null or category in ('general', 'meeting', 'research', 'decision', 'reference'));

commit;
