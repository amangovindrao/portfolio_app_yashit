# PortfolioOS — Versioning Guide

## App versioning
- Semantic versioning in `pubspec.yaml`: `MAJOR.MINOR.PATCH+BUILD`.
- MAJOR: breaking changes; MINOR: features; PATCH: fixes.
- Every release updates `CHANGELOG.md` (Keep a Changelog format) and is tagged
  `vX.Y.Z`.

## Content version history
Every create/update of a CMS record writes an immutable snapshot to
`version_history` (`entity_table`, `entity_id`, `version`, `snapshot`,
`created_by`, `created_at`) via `CmsRemoteDataSource.snapshotVersion`. Versions
increment per entity.

### Viewing & restoring
- `VersionHistoryRepository.list(table, id)` returns snapshots (newest first).
- `VersionHistorySheet` renders the timeline.
- **Restore**: write the chosen snapshot back through the entity's
  `update` (the snapshot is the full column map). **Compare/diff**: diff two
  snapshot maps field-by-field (UI is a planned enhancement).

## Database migrations
- Ordered, **additive** files in `supabase/migrations/` (`NNNN_name.sql`).
- Never edit a shipped migration; add a new one. Renames/drops only when safe
  and documented.

## API versioning
- Public REST/GraphQL endpoints are namespaced under `/v1` (see
  `API_DOCUMENTATION.md`).
