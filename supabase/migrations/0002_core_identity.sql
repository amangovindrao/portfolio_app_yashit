-- ════════════════════════════════════════════════════════════════════════════
--  PortfolioOS — 0002 · Core Identity & Tenancy
--  users → profiles, workspaces (tenants), workspace_members (RBAC join).
--  auth.users is managed by Supabase Auth; we mirror a public.users row via
--  trigger so foreign keys & RLS can reference it cleanly.
-- ════════════════════════════════════════════════════════════════════════════

-- ── public.users (mirror of auth.users) ──────────────────────────────────────
create table if not exists public.users (
  id          uuid primary key references auth.users (id) on delete cascade,
  email       citext unique not null,
  phone       text,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  deleted_at  timestamptz
);

-- ── profiles (1:1 with users, public-facing identity) ────────────────────────
create table if not exists public.profiles (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null unique references public.users (id) on delete cascade,
  display_name  text,
  handle        citext unique,
  avatar_url    text,
  bio           text,
  metadata      jsonb not null default '{}'::jsonb,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  deleted_at    timestamptz,
  status        record_status not null default 'active',
  visibility    visibility not null default 'public'
);

-- ── workspaces (the tenant boundary — everything hangs off this) ─────────────
create table if not exists public.workspaces (
  id            uuid primary key default gen_random_uuid(),
  name          text not null,
  slug          citext unique not null,
  owner_id      uuid not null references public.users (id) on delete restrict,
  plan          text not null default 'free',     -- free | pro | team (SaaS)
  settings      jsonb not null default '{}'::jsonb,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  created_by    uuid references public.users (id),
  updated_by    uuid references public.users (id),
  deleted_at    timestamptz,
  status        record_status not null default 'active',
  visibility    visibility not null default 'private'
);

-- ── workspace_members (RBAC: who can do what inside a workspace) ─────────────
create table if not exists public.workspace_members (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid not null references public.workspaces (id) on delete cascade,
  user_id       uuid not null references public.users (id) on delete cascade,
  role          workspace_role not null default 'viewer',
  invited_by    uuid references public.users (id),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  unique (workspace_id, user_id)
);

create index if not exists idx_workspace_members_user
  on public.workspace_members (user_id);
create index if not exists idx_workspace_members_workspace
  on public.workspace_members (workspace_id);
create index if not exists idx_workspaces_owner
  on public.workspaces (owner_id);
