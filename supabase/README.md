# Supabase — Backend Configuration

This folder is the source of truth for the PortfolioOS backend. Everything here
is designed to be **multi-tenant from day one** so the app scales from a single
user to a full SaaS without schema rewrites.

## Migration order

| File | Purpose |
| --- | --- |
| `migrations/0001_extensions_and_enums.sql` | `pgcrypto`, `citext`, `pg_trgm`; shared enums (`record_status`, `visibility`, `workspace_role`). |
| `migrations/0002_core_identity.sql` | `users`, `profiles`, `workspaces` (the tenant), `workspace_members` (RBAC). |
| `migrations/0003_content.sql` | All feature tables, each workspace-scoped, UUID-keyed, audited, soft-deletable. |
| `migrations/0004_functions_triggers.sql` | `updated_at` automation, new-user provisioning, RLS helper functions. |
| `migrations/0005_rls_policies.sql` | Default-deny Row Level Security on every table. |
| `migrations/0006_storage.sql` | Buckets + per-tenant object policies. |
| `seed.sql` | System themes. |

## Key design decisions

- **UUIDs everywhere.** No integer primary keys, so records are globally unique
  and safe to merge/replicate across environments and tenants.
- **`workspace_id` on every content row.** The workspace is the tenant boundary.
  A single index + RLS predicate isolates tenants completely.
- **Mandatory audit columns** (`created_at`, `updated_at`, `created_by`,
  `updated_by`, `deleted_at`, `status`, `visibility`) on every table — required
  for soft deletes, version history, and compliance.
- **Database-enforced authorization.** RLS is default-deny; the client cannot
  read or write another tenant's data even with a valid JWT. `is_workspace_member`
  and `has_workspace_role` are `SECURITY DEFINER` to avoid policy recursion.
- **Auto-onboarding.** `handle_new_user()` mirrors `auth.users`, creates a
  profile, and bootstraps a personal workspace with an `owner` membership so a
  brand-new account is immediately usable.
- **Storage tenancy by path prefix.** Objects are stored under
  `<bucket>/<workspace_id>/…`; the first path segment is matched against
  membership for object-level RLS.

## Local development

```bash
supabase start                 # boots local Postgres + Studio
supabase db reset              # applies migrations + seed.sql
```

## Backups

Use Supabase's automated daily backups (Pro plan) plus on-demand logical dumps
before each production migration:

```bash
supabase db dump -f backup_$(date +%F).sql
```
