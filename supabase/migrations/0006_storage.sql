-- ════════════════════════════════════════════════════════════════════════════
--  PortfolioOS — 0006 · Storage Buckets & Object Policies
--  Convention: object paths are prefixed with the workspace id, e.g.
--    project-media/<workspace_id>/<project_id>/<file>
--  so a single regex check ties an object to a tenant for RLS.
-- ════════════════════════════════════════════════════════════════════════════

-- ── Buckets (public where assets are world-visible, private for vault/docs) ──
insert into storage.buckets (id, name, public)
values
  ('avatars',       'avatars',       true),
  ('project-media', 'project-media', true),
  ('gallery',       'gallery',       true),
  ('theme-assets',  'theme-assets',  true),
  ('documents',     'documents',     false),
  ('resumes',       'resumes',       false),
  ('vault',         'vault',         false)
on conflict (id) do nothing;

-- Helper: extract the leading workspace-id segment from an object path.
create or replace function storage.first_segment(path text)
returns text language sql immutable as $$
  select split_part(path, '/', 1);
$$;

-- ── Public buckets: world-readable, members may write to their tenant prefix ──
do $$
declare b text;
begin
  foreach b in array array['avatars','project-media','gallery','theme-assets'] loop
    execute format($f$
      drop policy if exists %1$s_public_read on storage.objects;
    $f$, b);
  end loop;
end $$;

drop policy if exists public_buckets_read on storage.objects;
create policy public_buckets_read on storage.objects
  for select using (
    bucket_id in ('avatars','project-media','gallery','theme-assets')
  );

drop policy if exists public_buckets_write on storage.objects;
create policy public_buckets_write on storage.objects
  for insert with check (
    bucket_id in ('avatars','project-media','gallery','theme-assets')
    and public.is_workspace_member((storage.first_segment(name))::uuid)
  );

drop policy if exists public_buckets_update on storage.objects;
create policy public_buckets_update on storage.objects
  for update using (
    bucket_id in ('avatars','project-media','gallery','theme-assets')
    and public.is_workspace_member((storage.first_segment(name))::uuid)
  );

drop policy if exists public_buckets_delete on storage.objects;
create policy public_buckets_delete on storage.objects
  for delete using (
    bucket_id in ('avatars','project-media','gallery','theme-assets')
    and public.has_workspace_role((storage.first_segment(name))::uuid, 'editor')
  );

-- ── Private buckets: members-only on all operations ──────────────────────────
drop policy if exists private_buckets_all on storage.objects;
create policy private_buckets_all on storage.objects
  for all using (
    bucket_id in ('documents','resumes','vault')
    and public.is_workspace_member((storage.first_segment(name))::uuid)
  )
  with check (
    bucket_id in ('documents','resumes','vault')
    and public.is_workspace_member((storage.first_segment(name))::uuid)
  );
