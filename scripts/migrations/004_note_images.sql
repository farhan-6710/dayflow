-- 004: images in notes.
-- A public Storage bucket for images pasted, dropped or picked in the note editor.
-- Files live under `<user id>/<random name>`. Anyone with a file's exact link can view it
-- (links are unguessable); only the signed-in owner can upload to or delete from their own folder.
-- Storage deletes only files that the user may also read.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'note-images',
  'note-images',
  true,
  5242880, -- 5 MB
  array['image/png', 'image/jpeg', 'image/gif', 'image/webp']
)
on conflict (id) do nothing;

create policy "note_images_insert_own"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'note-images'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "note_images_read_own"
  on storage.objects for select
  to authenticated
  using (
    bucket_id = 'note-images'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "note_images_delete_own"
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'note-images'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );
