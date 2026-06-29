-- ════════════════════════════════════════════════════════════════════════════
--  PortfolioOS — 0001 · Extensions & Enums
--  Multi-tenant from day one. UUID everywhere. No integer surrogate keys.
-- ════════════════════════════════════════════════════════════════════════════

-- ── Extensions ───────────────────────────────────────────────────────────────
create extension if not exists "pgcrypto";   -- gen_random_uuid()
create extension if not exists "citext";      -- case-insensitive email/handle
create extension if not exists "pg_trgm";     -- fuzzy search indexes

-- ── Enums (mirror lib/shared/models/enums.dart) ──────────────────────────────
do $$ begin
  create type record_status as enum ('draft', 'active', 'archived', 'deleted');
exception when duplicate_object then null; end $$;

do $$ begin
  create type visibility as enum ('private', 'unlisted', 'public');
exception when duplicate_object then null; end $$;

do $$ begin
  create type workspace_role as enum ('owner', 'admin', 'editor', 'viewer', 'guest');
exception when duplicate_object then null; end $$;

do $$ begin
  create type theme_brightness as enum ('light', 'dark');
exception when duplicate_object then null; end $$;
