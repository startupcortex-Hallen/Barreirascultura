-- =============================================================================
-- BARREIRAS CULTURA - BUCKET E POLITICAS DE STORAGE
-- =============================================================================

insert into storage.buckets (
  id,
  name,
  public,
  file_size_limit,
  allowed_mime_types
)
values (
  'cultura-media',
  'cultura-media',
  true,
  10485760,
  array['image/jpeg', 'image/png', 'image/webp', 'image/gif']
)
on conflict (id) do nothing;

drop policy if exists cultura_media_public_read on storage.objects;
create policy cultura_media_public_read on storage.objects
  for select to anon, authenticated
  using (bucket_id = 'cultura-media');

drop policy if exists cultura_media_upload on storage.objects;
create policy cultura_media_upload on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'cultura-media'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists cultura_media_update on storage.objects;
create policy cultura_media_update on storage.objects
  for update to authenticated
  using (
    bucket_id = 'cultura-media'
    and (
      (storage.foldername(name))[1] = auth.uid()::text
      or cultura.bc_is_moderator()
    )
  )
  with check (
    bucket_id = 'cultura-media'
    and (
      (storage.foldername(name))[1] = auth.uid()::text
      or cultura.bc_is_moderator()
    )
  );

drop policy if exists cultura_media_delete on storage.objects;
create policy cultura_media_delete on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'cultura-media'
    and (
      (storage.foldername(name))[1] = auth.uid()::text
      or cultura.bc_is_moderator()
    )
  );
