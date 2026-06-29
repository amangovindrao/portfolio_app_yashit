# PortfolioOS — Database Schema

PostgreSQL on Supabase. Multi-tenant, UUID-keyed, fully audited, soft-deletable.
Migrations live in `supabase/migrations/` and are applied in order.

## Conventions (every content table)
| Column | Purpose |
| --- | --- |
| `id` uuid PK | `gen_random_uuid()` |
| `workspace_id` uuid | tenant scope → `workspaces(id)` |
| `created_at` / `updated_at` | timestamps (`updated_at` via trigger) |
| `created_by` / `updated_by` | audit → `users(id)` |
| `deleted_at` | soft delete |
| `status` | `record_status` (draft/active/archived/deleted) |
| `visibility` | `visibility` (private/unlisted/public) |
| `is_pinned` / `is_featured` / `position` | CMS lifecycle (0007) |

## Migrations
| File | Contents |
| --- | --- |
| `0001_extensions_and_enums` | pgcrypto, citext, pg_trgm; enums `record_status`, `visibility`, `workspace_role`, `theme_brightness` |
| `0002_core_identity` | `users`, `profiles`, `workspaces`, `workspace_members` |
| `0003_content` | portfolio, projects (+media,+stats), experience, education, skills, certificates, achievements, blogs, gallery, vault_*, themes, settings, notifications, seo, geo, resume(+versions), version_history, analytics, activity_logs |
| `0004_functions_triggers` | `touch_updated_at`, `handle_new_user`, `is_workspace_member`, `has_workspace_role` |
| `0005_rls_policies` | default-deny RLS on all tables |
| `0006_storage` | buckets + per-tenant object policies |
| `0007_cms_columns` | `is_pinned`/`is_featured`/`position` standardization |
| `0008_section_fields` | experience/education extra fields |
| `0009_vault` | nestable folders + encrypted-file metadata + trigram search |
| `0010_roles_rbac` | adds super_admin / manager / content_writer roles |

## Identity & tenancy
- `users` mirrors `auth.users` (trigger `handle_new_user`), which also creates a
  default workspace + owner membership on sign-up.
- `workspaces` is the tenant boundary; `workspace_members(workspace_id, user_id,
  role)` is the RBAC join (unique per pair).

## Indexes
- Per-tenant lookups on high-traffic tables; ordering indexes
  `(workspace_id, is_pinned desc, position asc)`; GIN trigram indexes on
  searchable text (`projects.title`, `skills.name`, `vault_files.name/ocr_text`).

## Normalization notes
- Rich, sparse attributes use JSONB (`projects.links`, `profiles.metadata`,
  `themes.tokens`) to avoid wide tables while staying queryable.
- `version_history` is a generic, polymorphic snapshot table keyed by
  `(entity_table, entity_id, version)`.
