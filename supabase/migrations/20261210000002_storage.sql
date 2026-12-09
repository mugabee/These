-- Twese — storage buckets for profile photos and driver documents.
-- Files are stored under a folder named after the owner's user id:
--   avatars/<user_id>/photo.jpg
--   driver-documents/<user_id>/national_id.jpg, licence.jpg, registration.jpg, car.jpg

insert into storage.buckets (id, name, public)
values ('avatars', 'avatars', false),
       ('driver-documents', 'driver-documents', false)
on conflict (id) do nothing;

-- Profile photos: you upload and replace your own; any signed-in user can view them
-- (riders and drivers see each other's photo, SRS FR-5.3, FR-8.1).
create policy avatars_read on storage.objects for select to authenticated
  using (bucket_id = 'avatars');
create policy avatars_insert_own on storage.objects for insert to authenticated
  with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);
create policy avatars_update_own on storage.objects for update to authenticated
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);
create policy avatars_delete_own on storage.objects for delete to authenticated
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);

-- Driver documents (ID, licence, registration): private. Only the owner and admins
-- can see them (SRS NFR-2.2, section 9.7).
create policy driver_docs_read on storage.objects for select to authenticated
  using (bucket_id = 'driver-documents'
         and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin()));
create policy driver_docs_insert_own on storage.objects for insert to authenticated
  with check (bucket_id = 'driver-documents' and (storage.foldername(name))[1] = auth.uid()::text);
create policy driver_docs_update_own on storage.objects for update to authenticated
  using (bucket_id = 'driver-documents' and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id = 'driver-documents' and (storage.foldername(name))[1] = auth.uid()::text);
