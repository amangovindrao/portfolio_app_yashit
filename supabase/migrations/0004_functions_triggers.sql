-- ════════════════════════════════════════════════════════════════════════════
--  PortfolioOS — 0004 · Functions & Triggers
--  * touch_updated_at()        keeps updated_at honest on every UPDATE.
--  * handle_new_user()         mirrors auth.users → public.users and bootstraps
--                              a personal workspace + owner membership so a new
--                              account is immediately usable (SaaS onboarding).
--  * is_workspace_member()/has_workspace_role() power the RLS policies.
-- ════════════════════════════════════════════════════════════════════════════

-- ── updated_at maintenance ───────────────────────────────────────────────────
create or replace function public.touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- Attach the trigger to every table that has an updated_at column.
do $$
declare
  t text;
begin
  for t in
    select c.table_name
    from information_schema.columns c
    where c.table_schema = 'public'
      and c.column_name = 'updated_at'
  loop
    execute format(
      'drop trigger if exists trg_touch_updated_at on public.%I;', t);
    execute format(
      'create trigger trg_touch_updated_at before update on public.%I
         for each row execute function public.touch_updated_at();', t);
  end loop;
end $$;

-- ── RLS helper functions (SECURITY DEFINER to avoid recursion) ───────────────
create or replace function public.is_workspace_member(ws uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.workspace_members m
    where m.workspace_id = ws and m.user_id = auth.uid()
  );
$$;

create or replace function public.has_workspace_role(ws uuid, min_role workspace_role)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  -- Lower enum index == higher privilege. Member qualifies if their role is at
  -- least as privileged as min_role.
  select exists (
    select 1 from public.workspace_members m
    where m.workspace_id = ws
      and m.user_id = auth.uid()
      and array_position(enum_range(null::workspace_role), m.role)
        <= array_position(enum_range(null::workspace_role), min_role)
  );
$$;

-- ── New-user provisioning ─────────────────────────────────────────────────────
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  new_ws_id uuid;
  base_slug citext;
begin
  -- 1. Mirror into public.users
  insert into public.users (id, email, phone)
  values (new.id, coalesce(new.email, concat(new.id, '@placeholder.local')), new.phone)
  on conflict (id) do nothing;

  -- 2. Create a profile
  insert into public.profiles (user_id, display_name, handle)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'display_name', split_part(new.email, '@', 1)),
    null
  )
  on conflict (user_id) do nothing;

  -- 3. Bootstrap a personal workspace + owner membership
  base_slug := lower(regexp_replace(split_part(coalesce(new.email, 'workspace'), '@', 1), '[^a-z0-9]+', '-', 'g'));
  insert into public.workspaces (name, slug, owner_id, created_by, updated_by)
  values ('My Workspace', base_slug || '-' || substr(new.id::text, 1, 8), new.id, new.id, new.id)
  returning id into new_ws_id;

  insert into public.workspace_members (workspace_id, user_id, role, invited_by)
  values (new_ws_id, new.id, 'owner', new.id);

  return new;
end;
$$;

drop trigger if exists trg_handle_new_user on auth.users;
create trigger trg_handle_new_user
  after insert on auth.users
  for each row execute function public.handle_new_user();
