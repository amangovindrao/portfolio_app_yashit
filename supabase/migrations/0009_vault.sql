-- ════════════════════════════════════════════════════════════════════════════
--  PortfolioOS — 0009 · Vault enhancements (additive)
--  Turns vault_categories into a nestable folder tree and enriches vault_files
--  with the metadata the encrypted Vault needs (tags, favorites, OCR text,
--  original filename, encryption IV). All client-side AES-256 — only ciphertext
--  ever reaches Storage; keys live in the device keystore, never in the DB.
-- ════════════════════════════════════════════════════════════════════════════

-- ── Folders (vault_categories used as a nestable tree) ───────────────────────
alter table public.vault_categories
  add column if not exists parent_id uuid
    references public.vault_categories (id) on delete cascade,
  add column if not exists color text;

create index if not exists idx_vault_categories_parent
  on public.vault_categories (workspace_id, parent_id);

-- ── Files ────────────────────────────────────────────────────────────────────
alter table public.vault_files
  add column if not exists folder_id uuid
    references public.vault_categories (id) on delete set null,
  add column if not exists original_name text,
  add column if not exists extension text,
  add column if not exists doc_category text,         -- Identity / Academic / …
  add column if not exists tags text[] not null default '{}',
  add column if not exists is_favorite boolean not null default false,
  add column if not exists is_pinned boolean not null default false,
  add column if not exists is_featured boolean not null default false,
  add column if not exists position integer not null default 0,
  add column if not exists ocr_text text,
  add column if not exists checksum text;

create index if not exists idx_vault_files_folder
  on public.vault_files (workspace_id, folder_id);
create index if not exists idx_vault_files_favorite
  on public.vault_files (workspace_id, is_favorite);

-- Trigram search over filename + OCR text.
create index if not exists idx_vault_files_name_trgm
  on public.vault_files using gin (name gin_trgm_ops);
create index if not exists idx_vault_files_ocr_trgm
  on public.vault_files using gin (ocr_text gin_trgm_ops);

-- The 'vault' Storage bucket + its members-only RLS policy were created in
-- migration 0006; no change required here.
