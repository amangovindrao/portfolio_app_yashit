# PortfolioOS — Project Memory

Living context for anyone (human or AI) continuing this project. Read this
first. Update it whenever a significant decision is made.

## What this is

A multi-tenant **Portfolio Management Operating System**. Single user today,
SaaS tomorrow. The architecture must never assume a single user.

## Current state (end of Phase 1)

- Flutter app boots on all platforms to a "Foundation Ready" screen.
- `flutter analyze` → 0 issues; `flutter test` → green.
- No business features yet — by design.

## Current state (Phase 2 — CMS engine + first verticals)

- Generic, reusable **CMS engine** built and in use:
  - `shared/domain/cms_entity.dart`, `cms_repository.dart`, `query_params.dart`.
  - `shared/data/cms_remote_data_source.dart` + `base_cms_repository.dart`
    implement the full lifecycle once (create/edit/delete/duplicate/archive/
    restore/publish/visibility/ordering/pin/feature/bulk/realtime + version
    snapshots).
  - `shared/presentation/cms_list_controller.dart` implements list UI state
    (search/filter/sort/pagination/selection/bulk + all actions) once.
- **Workspace context** resolves the active tenant (`features/workspace`).
- **Dashboard shell** (`features/dashboard`): liquid-glass responsive sidebar
  (data-driven from `CmsSection`), home dashboard with live aggregated stats.
- **Reference verticals**: Projects (full) and Skills (full) — Skills differs
  only by `titleColumn: 'name'`, proving the engine generalizes.
- **Generic `CmsListScaffold<T>`** turns a new section into ~5 small files; live
  sections now: Dashboard, Projects, Experience, Education, Skills,
  Certificates, Achievements.
- **Version history** viewer (`features/version_history`) reads snapshots.
- Migration `0007_cms_columns.sql` standardizes `is_pinned`/`is_featured`/
  `position` across content tables (folds away `projects.featured`).
- `flutter analyze` → 0 issues; `flutter test` → green (15 tests).

## Current state (Phase 3 — Vault + Global Search)

- **Private Vault** (`features/vault`): client-side AES-256 encryption. Files
  are encrypted before upload; only ciphertext is stored. Per-workspace key in
  the OS keystore via `VaultKeyService` (never in DB). PIN + biometric lock
  (`VaultLockController`/`VaultGate`), nested folders, favorites, trash, secure
  delete, multi-file upload (`file_picker`), and a decrypting preview.
- **Global Search** (`features/search`): one query fans out across all content
  tables + vault metadata; results deep-link to the section.
- Migrations `0008` (section fields) and `0009` (vault) are additive.
- Deps added (additive): `file_picker`, `share_plus`.
- `flutter analyze` → 0 issues; `flutter test` → green (24 tests).

### Vault security model (read before changing)
- Keys never leave the keystore and are never written to Supabase.
- Storage path is always `<workspace_id>/<fileId>.enc`; Storage RLS (migration
  0006) matches the first path segment to workspace membership.
- `iv` is per-file and stored on the row (not secret). `checksum` is SHA-256 of
  the plaintext for integrity.

### Deferred (not yet built)
- AI Assistant (needs an external LLM API key — build the chat UI + a provider
  abstraction, do not bundle a key), Notifications center, OCR text extraction
  (column + search exist; extraction is a pluggable step), offline/sync engine,
  import/export. All shell entries already exist.

## Current state (Phase 4 — SaaS core)

- **RBAC**: `core/auth/permission.dart` (`Permission`, `RbacPolicy` matrix),
  expanded `WorkspaceRole` (8 tiers, `wireName` for DB), `PermissionGuard`,
  `currentPermissionsProvider`/`canProvider`. DB enum extended in migration 0010.
- **Team**: `WorkspaceRepository` member ops (members/invite/changeRole/remove/
  transferOwnership), `MembersController`, `WorkspacePage`, sidebar workspace
  switcher.
- **Settings/Accessibility/Localization**: `AppSettings`/`SettingsController`
  (reduced motion, high contrast, text scale, locale) applied in `PortfolioOsApp`;
  en/hi/es via generated `AppLocalizations`.
- **Profile**: `ProfileRepository` + `ProfilePage` (profiles table + JSONB).
- **Templates**: `PortfolioTemplate` + `TemplateRegistry` (installable, data-driven).
- Live sections now also: Workspace, Profile, Settings (plus all prior).
- `flutter analyze` → 0 issues; `flutter test` → 30 passing.

### RBAC rules (read before changing)
- App-side permission checks are for UX only; **RLS is the security boundary**.
- `WorkspaceRole` order must match the Postgres enum order (migrations 0001+0010)
  because `has_workspace_role` compares by ordinal. Serialize via `wireName`.

## How to add a new CMS section (recipe)

A new section is ~5 small files thanks to the engine:

1. **Entity** `features/<x>/domain/entities/<x>.dart` — implement `CmsEntity`
   (map `title` to the natural column), add `fromMap`/`toMap`/`copyWith`/`draft`.
2. **Repository** `features/<x>/data/repositories/<x>_repository_impl.dart` —
   extend `BaseCmsRepository<X>`, pass table, `searchColumns`, mappers and
   (if needed) `titleColumn`.
3. **Controller** `features/<x>/presentation/controllers/<x>_controller.dart` —
   extend `CmsListController<X>`; wire `repository` + `workspaceId`. Expose an
   `AsyncNotifierProvider`.
4. **UI** — a card/list + an editor sheet (copy Projects/Skills as templates).
5. **Register** the section in `CmsShell._bodyFor` (or flip `isLive`).
6. Add a migration only if new columns/tables are required (additive).

## Hard rules (do not violate)

1. **Multi-tenant always.** Every content table/model/API/storage path is
   scoped by `workspace_id`. Never write single-user-only code.
2. **UUIDs only.** No integer surrogate keys.
3. **Audit columns on every table:** `created_at`, `updated_at`, `created_by`,
   `updated_by`, `deleted_at`, `status`, `visibility`.
4. **Clean architecture boundaries.** Presentation → Domain → Data. Features
   never import each other's internals.
5. **No magic values.** Use `design_system/tokens` and `core/constants`.
6. **Errors as values.** Data layer throws; repositories map to `Failure` and
   return `Result<T>`. UI never sees raw exceptions.
7. **Secrets only in `SecureStorageService`** (OS keystore). Never Hive/prefs.
8. **Security in the DB.** RLS is the real authorization layer; the client is
   not trusted.
9. **Keep `flutter analyze` at 0 issues.**

## Key locations

| Need | Where |
| --- | --- |
| Startup pipeline | `lib/bootstrap.dart` |
| DI registrations | `lib/core/di/injector.dart` |
| Env/config | `lib/core/config/` |
| Theme engine | `lib/design_system/theme/` |
| Tokens | `lib/design_system/tokens/` |
| Result/Failure | `lib/core/result/`, `lib/core/error/` |
| Use case base | `lib/core/usecase/usecase.dart` |
| Base entity + enums | `lib/shared/` |
| Backend schema | `supabase/migrations/` |

## Decisions log

- **Riverpod** over Bloc — less boilerplate, compile-safe, easy provider
  overrides for tests.
- **get_it for infrastructure**, Riverpod for app/feature state — get_it holds
  SDK singletons (Supabase/Firebase/Dio); Riverpod holds reactive state.
- **hive_ce** (community fork) chosen over `isar` for active maintenance and a
  simple TTL-envelope cache model.
- **Data-driven themes** — palettes are data so SaaS users can author themes
  without code changes.
- **Graceful degradation** — Firebase/Supabase init failures are non-fatal in
  dev so the app boots without full credentials.
- **`anonKey`** kept for the current Supabase SDK; `publishableKey` migration is
  tracked for a future SDK bump.

## How to extend (per feature)

1. Define entity (implements `BaseEntity`) + repository interface in `domain/`.
2. Add DTO models (freezed) + datasource + repo impl in `data/`.
3. Add use cases in `domain/usecases/`.
4. Add Riverpod controllers + pages/widgets in `presentation/`.
5. Register dependencies in a `register<Feature>Dependencies(sl)` function.
6. Add routes to `core/router/`.
7. Add a migration under `supabase/migrations/` if new tables are needed
   (additive only).
8. Write tests; run `dart run build_runner build` and `flutter analyze`.

## Open follow-ups for Phase 2

- Generate `firebase_options.dart` via `flutterfire configure`.
- Replace the foundation router redirect with real auth guards.
- Wire `SessionManager` activity to a global pointer/keyboard listener.
