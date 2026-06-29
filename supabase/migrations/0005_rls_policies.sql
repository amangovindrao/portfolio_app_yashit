-- ════════════════════════════════════════════════════════════════════════════
--  PortfolioOS — 0005 · Row Level Security
--  Default-deny. Tenant isolation is enforced in the database, not the client.
--  Two policy shapes:
--    A) Identity tables (users/profiles/workspaces/members) — bespoke rules.
--    B) Workspace-scoped content tables — generated uniformly via a loop:
--         read  : member can view (or row is public)
--         write : editor+ can mutate
-- ════════════════════════════════════════════════════════════════════════════

-- ── Enable RLS on every public table ─────────────────────────────────────────
do $$
declare t text;
begin
  for t in
    select table_name from information_schema.tables
    where table_schema = 'public' and table_type = 'BASE TABLE'
  loop
    execute format('alter table public.%I enable row level security;', t);
  end loop;
end $$;

-- ── A) Identity tables ────────────────────────────────────────────────────────
drop policy if exists users_self_select on public.users;
create policy users_self_select on public.users
  for select using (id = auth.uid());

drop policy if exists users_self_update on public.users;
create policy users_self_update on public.users
  for update using (id = auth.uid()) with check (id = auth.uid());

drop policy if exists profiles_public_or_self_select on public.profiles;
create policy profiles_public_or_self_select on public.profiles
  for select using (visibility = 'public' or user_id = auth.uid());

drop policy if exists profiles_self_write on public.profiles;
create policy profiles_self_write on public.profiles
  for all using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists workspaces_member_select on public.workspaces;
create policy workspaces_member_select on public.workspaces
  for select using (public.is_workspace_member(id) or visibility = 'public');

drop policy if exists workspaces_owner_insert on public.workspaces;
create policy workspaces_owner_insert on public.workspaces
  for insert with check (owner_id = auth.uid());

drop policy if exists workspaces_admin_update on public.workspaces;
create policy workspaces_admin_update on public.workspaces
  for update using (public.has_workspace_role(id, 'admin'))
  with check (public.has_workspace_role(id, 'admin'));

drop policy if exists workspaces_owner_delete on public.workspaces;
create policy workspaces_owner_delete on public.workspaces
  for delete using (owner_id = auth.uid());

drop policy if exists members_select on public.workspace_members;
create policy members_select on public.workspace_members
  for select using (public.is_workspace_member(workspace_id));

drop policy if exists members_manage on public.workspace_members;
create policy members_manage on public.workspace_members
  for all using (public.has_workspace_role(workspace_id, 'admin'))
  with check (public.has_workspace_role(workspace_id, 'admin'));

-- ── B) Workspace-scoped content tables ───────────────────────────────────────
do $$
declare
  t text;
  ws_tables text[] := array[
    'portfolio','portfolio_sections','projects','project_media','project_stats',
    'experience','education','skills','certificates','achievements',
    'blogs','gallery','vault_files','vault_categories','themes','settings',
    'notifications','seo','geo','resume','resume_versions','version_history',
    'analytics','activity_logs'
  ];
begin
  foreach t in array ws_tables loop
    -- READ: any workspace member; public rows are world-readable if the column
    -- exists. We keep it simple: members can always read their tenant's rows.
    execute format($f$
      drop policy if exists %1$s_select on public.%1$s;
      create policy %1$s_select on public.%1$s
        for select using (public.is_workspace_member(workspace_id));
    $f$, t);

    -- INSERT/UPDATE/DELETE: editor or higher.
    execute format($f$
      drop policy if exists %1$s_insert on public.%1$s;
      create policy %1$s_insert on public.%1$s
        for insert with check (public.has_workspace_role(workspace_id, 'editor'));
    $f$, t);

    execute format($f$
      drop policy if exists %1$s_update on public.%1$s;
      create policy %1$s_update on public.%1$s
        for update using (public.has_workspace_role(workspace_id, 'editor'))
        with check (public.has_workspace_role(workspace_id, 'editor'));
    $f$, t);

    execute format($f$
      drop policy if exists %1$s_delete on public.%1$s;
      create policy %1$s_delete on public.%1$s
        for delete using (public.has_workspace_role(workspace_id, 'admin'));
    $f$, t);
  end loop;
end $$;

-- Public read for published portfolio content (anonymous visitors viewing a
-- live site). Layered as additional permissive SELECT policies.
drop policy if exists portfolio_public_read on public.portfolio;
create policy portfolio_public_read on public.portfolio
  for select using (visibility = 'public' and status = 'active');

drop policy if exists projects_public_read on public.projects;
create policy projects_public_read on public.projects
  for select using (visibility = 'public' and status = 'active');

drop policy if exists blogs_public_read on public.blogs;
create policy blogs_public_read on public.blogs
  for select using (visibility = 'public' and status = 'active' and published_at is not null);
