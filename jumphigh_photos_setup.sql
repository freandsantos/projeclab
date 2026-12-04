-- Jumphigh product photos (4 Dec 2026). Migration "jumphigh_product_photos".
-- Adds jh_products.photo and a public "jh-photos" storage bucket.
-- Anyone with the link can view a photo (the Sell screen needs that), but only
-- Jumphigh managers (is_jh_admin()) can upload, replace or delete them, and nobody can list the bucket.
alter table public.jh_products add column if not exists photo text;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('jh-photos', 'jh-photos', true, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public = true, file_size_limit = 5242880, allowed_mime_types = array['image/jpeg','image/png','image/webp'];

drop policy if exists "Jumphigh managers upload photos" on storage.objects;
drop policy if exists "Jumphigh managers update photos" on storage.objects;
drop policy if exists "Jumphigh managers delete photos" on storage.objects;
create policy "Jumphigh managers upload photos" on storage.objects for insert to authenticated
  with check (bucket_id = 'jh-photos' and public.is_jh_admin());
create policy "Jumphigh managers update photos" on storage.objects for update to authenticated
  using (bucket_id = 'jh-photos' and public.is_jh_admin()) with check (bucket_id = 'jh-photos' and public.is_jh_admin());
create policy "Jumphigh managers delete photos" on storage.objects for delete to authenticated
  using (bucket_id = 'jh-photos' and public.is_jh_admin());
