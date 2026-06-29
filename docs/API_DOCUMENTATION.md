# PortfolioOS — Data Access & API

PortfolioOS talks to Supabase via the SDK (PostgREST + Storage + Realtime) and,
for custom endpoints, via `DioClient` to Supabase Edge Functions. All access is
RLS-scoped by `workspace_id`.

## Repository contract (internal API)
`CmsRepository<T>` is the canonical data API every section exposes:

| Method | Effect |
| --- | --- |
| `list(ws, QueryParams)` | filtered/sorted/paged list (`PageResult<T>`) |
| `watch(ws)` | realtime stream |
| `getById(ws, id)` / `create` / `update` | basic CRUD |
| `softDelete` / `restore` / `hardDelete` | lifecycle |
| `duplicate` / `archive` | lifecycle |
| `publish` / `unpublish` / `setVisibility` | publishing |
| `setPinned` / `setFeatured` / `reorder` | ordering |
| `bulkPatch(ws, ids, patch)` | bulk actions |

All return `Result<T>` (`Success | ResultFailure`) — never throw across layers.

## Query semantics
`QueryParams` → PostgREST: `eq(workspace_id)`, `inFilter(status)`,
`or(col.ilike.%q%)`, `contains(tags)`, `order`, `range(from, from+pageSize)`
(one extra row computes `hasMore`).

## Storage
`SupabaseStorageClient` buckets (see `0006_storage.sql`). Vault objects are
`<workspace_id>/<fileId>.enc` (AES-256 ciphertext). Public buckets are
world-readable; writes require workspace membership on the path prefix.

## Edge Functions (custom API)
`DioClient` targets `API_BASE_URL` (`.../functions/v1`) with auth/retry/logging
interceptors. Use this for AI calls, domain verification, exports, webhooks.

## Future public API (architecture-ready)
- **REST**: expose read-only published content via PostgREST views or Edge
  Functions keyed by `visibility = public`.
- **GraphQL**: Supabase `pg_graphql` is available; gate with the same RLS.
- Versioned under `/v1`; rate-limited at the gateway.
