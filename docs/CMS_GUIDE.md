# PortfolioOS — CMS Guide

Every content section runs on one shared engine, so sections are consistent and
new ones are tiny to add.

## The engine
- **Domain**: `CmsEntity` (id, workspaceId, title, position, isPinned,
  isFeatured, status, visibility, audit) and `CmsRepository<T>` (the full
  lifecycle contract).
- **Data**: `CmsRemoteDataSource` (Supabase queries + version snapshots) and
  `BaseCmsRepository<T>` (implements every lifecycle op once: create, edit,
  soft/hard delete, duplicate, archive, restore, publish, unpublish, visibility,
  pin, feature, reorder, bulk, realtime watch).
- **Presentation**: `CmsListController<T>` (search/filter/sort/pagination/
  selection + all actions) and `CmsListScaffold<T>` (the full section screen).

## Live sections
Dashboard, Projects, Experience, Education, Skills, Certificates, Achievements,
Vault, Search, Workspace, Profile, Settings. Remaining sections render
`ModuleScaffoldView` until surfaced.

## Add a new section (≈5 files)
1. **Entity** implementing `CmsEntity` (map `title` to the natural column) with
   `fromMap` / `toMap` / `copyWith` / `draft`.
2. **Repository** extending `BaseCmsRepository<T>` — pass table, `searchColumns`,
   mappers and (if not `title`) `titleColumn`.
3. **Controller** extending `CmsListController<T>`; wire `repository` +
   `workspaceId`; expose an `AsyncNotifierProvider`.
4. **Screen** = `CmsListScaffold<T>` with a `rowBuilder` and `editorBuilder`.
5. Register in `CmsShell._bodyFor` and flip `isLive` in `CmsSection`.
6. Add an **additive** migration only if new columns/tables are needed.

## Lifecycle semantics
- Soft delete sets `status=deleted` + `deleted_at`; restore clears them.
- Publish = `status=active` + `visibility=public`; unpublish = `visibility=private`.
- Every create/update writes a `version_history` snapshot (best-effort).
- Reorder persists `position`; bulk actions patch many rows at once.
