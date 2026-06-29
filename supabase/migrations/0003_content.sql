-- ════════════════════════════════════════════════════════════════════════════
--  PortfolioOS — 0003 · Content Domain
--  Every table is workspace-scoped, UUID-keyed, fully audited and
--  soft-deletable. This is the convention enforced by lib/shared/domain/
--  base_entity.dart. Domain-specific columns are kept lean here; later prompts
--  extend them via additive migrations.
-- ════════════════════════════════════════════════════════════════════════════

-- Convention helper note:
--   id           uuid primary key default gen_random_uuid()
--   workspace_id uuid not null references workspaces(id) on delete cascade
--   created_at / updated_at / deleted_at
--   created_by / updated_by  -> users(id)
--   status       record_status, visibility visibility

-- ── portfolio (one publishable site per workspace, but modelled 1:N ready) ───
create table if not exists public.portfolio (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid not null references public.workspaces (id) on delete cascade,
  title         text not null,
  slug          citext not null,
  theme_id      uuid,
  is_primary    boolean not null default true,
  metadata      jsonb not null default '{}'::jsonb,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  created_by    uuid references public.users (id),
  updated_by    uuid references public.users (id),
  deleted_at    timestamptz,
  status        record_status not null default 'draft',
  visibility    visibility not null default 'private',
  unique (workspace_id, slug)
);

create table if not exists public.portfolio_sections (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid not null references public.workspaces (id) on delete cascade,
  portfolio_id  uuid not null references public.portfolio (id) on delete cascade,
  kind          text not null,                  -- hero | about | projects | ...
  position      integer not null default 0,
  config        jsonb not null default '{}'::jsonb,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  created_by    uuid references public.users (id),
  updated_by    uuid references public.users (id),
  deleted_at    timestamptz,
  status        record_status not null default 'active',
  visibility    visibility not null default 'private'
);

-- ── projects + media + stats ─────────────────────────────────────────────────
create table if not exists public.projects (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid not null references public.workspaces (id) on delete cascade,
  title         text not null,
  slug          citext not null,
  summary       text,
  description   text,
  tags          text[] not null default '{}',
  links         jsonb not null default '{}'::jsonb,
  featured      boolean not null default false,
  position      integer not null default 0,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  created_by    uuid references public.users (id),
  updated_by    uuid references public.users (id),
  deleted_at    timestamptz,
  status        record_status not null default 'draft',
  visibility    visibility not null default 'private',
  unique (workspace_id, slug)
);

create table if not exists public.project_media (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid not null references public.workspaces (id) on delete cascade,
  project_id    uuid not null references public.projects (id) on delete cascade,
  storage_path  text not null,
  media_type    text not null default 'image',  -- image | video | document
  position      integer not null default 0,
  metadata      jsonb not null default '{}'::jsonb,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  created_by    uuid references public.users (id),
  updated_by    uuid references public.users (id),
  deleted_at    timestamptz,
  status        record_status not null default 'active',
  visibility    visibility not null default 'private'
);

create table if not exists public.project_stats (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid not null references public.workspaces (id) on delete cascade,
  project_id    uuid not null references public.projects (id) on delete cascade,
  views         bigint not null default 0,
  likes         bigint not null default 0,
  shares        bigint not null default 0,
  updated_at    timestamptz not null default now(),
  unique (project_id)
);

-- ── experience / education / skills / certificates / achievements ────────────
create table if not exists public.experience (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid not null references public.workspaces (id) on delete cascade,
  company       text not null,
  role          text not null,
  location      text,
  start_date    date,
  end_date      date,
  is_current    boolean not null default false,
  description   text,
  position      integer not null default 0,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  created_by    uuid references public.users (id),
  updated_by    uuid references public.users (id),
  deleted_at    timestamptz,
  status        record_status not null default 'active',
  visibility    visibility not null default 'private'
);

create table if not exists public.education (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid not null references public.workspaces (id) on delete cascade,
  institution   text not null,
  degree        text,
  field         text,
  start_date    date,
  end_date      date,
  description   text,
  position      integer not null default 0,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  created_by    uuid references public.users (id),
  updated_by    uuid references public.users (id),
  deleted_at    timestamptz,
  status        record_status not null default 'active',
  visibility    visibility not null default 'private'
);

create table if not exists public.skills (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid not null references public.workspaces (id) on delete cascade,
  name          text not null,
  category      text,
  proficiency   smallint check (proficiency between 0 and 100),
  position      integer not null default 0,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  created_by    uuid references public.users (id),
  updated_by    uuid references public.users (id),
  deleted_at    timestamptz,
  status        record_status not null default 'active',
  visibility    visibility not null default 'private'
);

create table if not exists public.certificates (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid not null references public.workspaces (id) on delete cascade,
  title         text not null,
  issuer        text,
  issued_at     date,
  expires_at    date,
  credential_id text,
  credential_url text,
  storage_path  text,
  position      integer not null default 0,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  created_by    uuid references public.users (id),
  updated_by    uuid references public.users (id),
  deleted_at    timestamptz,
  status        record_status not null default 'active',
  visibility    visibility not null default 'private'
);

create table if not exists public.achievements (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid not null references public.workspaces (id) on delete cascade,
  title         text not null,
  description   text,
  achieved_at   date,
  position      integer not null default 0,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  created_by    uuid references public.users (id),
  updated_by    uuid references public.users (id),
  deleted_at    timestamptz,
  status        record_status not null default 'active',
  visibility    visibility not null default 'private'
);

-- ── blog / gallery ───────────────────────────────────────────────────────────
create table if not exists public.blogs (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid not null references public.workspaces (id) on delete cascade,
  title         text not null,
  slug          citext not null,
  excerpt       text,
  content       text,
  cover_path    text,
  tags          text[] not null default '{}',
  published_at  timestamptz,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  created_by    uuid references public.users (id),
  updated_by    uuid references public.users (id),
  deleted_at    timestamptz,
  status        record_status not null default 'draft',
  visibility    visibility not null default 'private',
  unique (workspace_id, slug)
);

create table if not exists public.gallery (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid not null references public.workspaces (id) on delete cascade,
  title         text,
  storage_path  text not null,
  media_type    text not null default 'image',
  position      integer not null default 0,
  metadata      jsonb not null default '{}'::jsonb,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  created_by    uuid references public.users (id),
  updated_by    uuid references public.users (id),
  deleted_at    timestamptz,
  status        record_status not null default 'active',
  visibility    visibility not null default 'private'
);

-- ── vault (private, client-side encrypted) ───────────────────────────────────
create table if not exists public.vault_categories (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid not null references public.workspaces (id) on delete cascade,
  name          text not null,
  icon          text,
  position      integer not null default 0,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  created_by    uuid references public.users (id),
  updated_by    uuid references public.users (id),
  deleted_at    timestamptz,
  status        record_status not null default 'active',
  visibility    visibility not null default 'private'
);

create table if not exists public.vault_files (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid not null references public.workspaces (id) on delete cascade,
  category_id   uuid references public.vault_categories (id) on delete set null,
  name          text not null,
  storage_path  text not null,            -- points to private 'vault' bucket
  encrypted     boolean not null default true,
  iv            text,                     -- AES IV (ciphertext stored in bucket)
  size_bytes    bigint,
  mime_type     text,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  created_by    uuid references public.users (id),
  updated_by    uuid references public.users (id),
  deleted_at    timestamptz,
  status        record_status not null default 'active',
  visibility    visibility not null default 'private'
);

-- ── themes (data-driven theme engine; custom SaaS themes live here) ──────────
create table if not exists public.themes (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid references public.workspaces (id) on delete cascade,
  label         text not null,
  is_system     boolean not null default false,
  brightness    theme_brightness not null default 'light',
  tokens        jsonb not null default '{}'::jsonb,  -- palette + token overrides
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  created_by    uuid references public.users (id),
  updated_by    uuid references public.users (id),
  deleted_at    timestamptz,
  status        record_status not null default 'active',
  visibility    visibility not null default 'private'
);

-- ── settings / notifications ─────────────────────────────────────────────────
create table if not exists public.settings (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid not null references public.workspaces (id) on delete cascade,
  scope         text not null default 'workspace',  -- workspace | user
  data          jsonb not null default '{}'::jsonb,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  created_by    uuid references public.users (id),
  updated_by    uuid references public.users (id),
  unique (workspace_id, scope)
);

create table if not exists public.notifications (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid not null references public.workspaces (id) on delete cascade,
  user_id       uuid not null references public.users (id) on delete cascade,
  title         text not null,
  body          text,
  type          text not null default 'info',
  payload       jsonb not null default '{}'::jsonb,
  read_at       timestamptz,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  deleted_at    timestamptz,
  status        record_status not null default 'active',
  visibility    visibility not null default 'private'
);

-- ── seo / geo ─────────────────────────────────────────────────────────────────
create table if not exists public.seo (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid not null references public.workspaces (id) on delete cascade,
  portfolio_id  uuid references public.portfolio (id) on delete cascade,
  meta_title    text,
  meta_description text,
  keywords      text[] not null default '{}',
  og_image_path text,
  canonical_url text,
  robots        text not null default 'index,follow',
  structured_data jsonb not null default '{}'::jsonb,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  created_by    uuid references public.users (id),
  updated_by    uuid references public.users (id),
  deleted_at    timestamptz,
  status        record_status not null default 'active',
  visibility    visibility not null default 'public'
);

create table if not exists public.geo (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid not null references public.workspaces (id) on delete cascade,
  country       text,
  region        text,
  city          text,
  latitude      double precision,
  longitude     double precision,
  timezone      text,
  metadata      jsonb not null default '{}'::jsonb,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  created_by    uuid references public.users (id),
  updated_by    uuid references public.users (id),
  deleted_at    timestamptz,
  status        record_status not null default 'active',
  visibility    visibility not null default 'private'
);

-- ── resume + versions ─────────────────────────────────────────────────────────
create table if not exists public.resume (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid not null references public.workspaces (id) on delete cascade,
  title         text not null default 'Resume',
  current_version uuid,
  data          jsonb not null default '{}'::jsonb,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  created_by    uuid references public.users (id),
  updated_by    uuid references public.users (id),
  deleted_at    timestamptz,
  status        record_status not null default 'active',
  visibility    visibility not null default 'private'
);

create table if not exists public.resume_versions (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid not null references public.workspaces (id) on delete cascade,
  resume_id     uuid not null references public.resume (id) on delete cascade,
  version       integer not null,
  snapshot      jsonb not null default '{}'::jsonb,
  storage_path  text,
  created_at    timestamptz not null default now(),
  created_by    uuid references public.users (id),
  unique (resume_id, version)
);

-- ── version_history (generic snapshots for any record) ───────────────────────
create table if not exists public.version_history (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid not null references public.workspaces (id) on delete cascade,
  entity_table  text not null,
  entity_id     uuid not null,
  version       integer not null,
  snapshot      jsonb not null default '{}'::jsonb,
  created_at    timestamptz not null default now(),
  created_by    uuid references public.users (id)
);

create index if not exists idx_version_history_entity
  on public.version_history (entity_table, entity_id);

-- ── analytics (event stream) ─────────────────────────────────────────────────
create table if not exists public.analytics (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid not null references public.workspaces (id) on delete cascade,
  event         text not null,
  source        text,
  properties    jsonb not null default '{}'::jsonb,
  occurred_at   timestamptz not null default now(),
  created_at    timestamptz not null default now()
);

create index if not exists idx_analytics_workspace_time
  on public.analytics (workspace_id, occurred_at desc);

-- ── activity_logs (audit trail) ──────────────────────────────────────────────
create table if not exists public.activity_logs (
  id            uuid primary key default gen_random_uuid(),
  workspace_id  uuid references public.workspaces (id) on delete cascade,
  actor_id      uuid references public.users (id),
  action        text not null,
  entity_table  text,
  entity_id     uuid,
  context       jsonb not null default '{}'::jsonb,
  ip_address    inet,
  created_at    timestamptz not null default now()
);

create index if not exists idx_activity_logs_workspace_time
  on public.activity_logs (workspace_id, created_at desc);

-- Helpful per-tenant lookup indexes for the high-traffic tables.
create index if not exists idx_projects_workspace on public.projects (workspace_id);
create index if not exists idx_blogs_workspace on public.blogs (workspace_id);
create index if not exists idx_gallery_workspace on public.gallery (workspace_id);
create index if not exists idx_notifications_user on public.notifications (user_id, read_at);
