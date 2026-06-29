# Changelog

All notable changes to PortfolioOS are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and this project
adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Planned
- AI Assistant chat (Edge Function proxy), Notifications center, Resume builder,
  Gallery/Blog/SEO/GEO/Analytics screens, version diff/restore UI, custom-domain
  verification function, offline/sync engine.

## [0.4.0] — 2026-06-28

### Added — SaaS core (Phase 4)
- **RBAC**: full role tier set (owner, super_admin, admin, manager, editor,
  content_writer, viewer, guest) with a data-driven `RbacPolicy` permission
  matrix, `currentPermissionsProvider`, `canProvider`, and a `PermissionGuard`
  widget. Migration `0010_roles_rbac.sql` extends the DB enum.
- **Team collaboration**: members management (list with avatars/roles, invite by
  email, change role, remove, transfer ownership) + workspace switcher in the
  sidebar. RLS-enforced.
- **Settings**: appearance (theme variant + mode), accessibility (reduce motion,
  high contrast, text size) and language — persisted and applied app-wide.
- **Accessibility**: reduced motion, high-contrast theme, dynamic text scaling
  wired through `MediaQuery` + a high-contrast `ThemeData` transform.
- **Localization**: en/hi/es ARB + generated `AppLocalizations`, locale provider,
  delegates wired into `MaterialApp`.
- **Profile**: editor backed by the `profiles` table (core columns + JSONB
  metadata for extensible fields).
- **Template engine**: `PortfolioTemplate` + `TemplateRegistry` (installable,
  data-driven, content-invariant) — Developer/Designer/Founder/Minimal built-ins.
- **Docs**: SECURITY, DATABASE_SCHEMA, THEME_GUIDE, CMS_GUIDE, ENVIRONMENT_SETUP,
  DEPLOYMENT, TESTING_GUIDE, API_DOCUMENTATION, VERSIONING_GUIDE, AI_GUIDE.
- **CI**: added `gen-l10n` step and an iOS (no-codesign) build job.

### Quality
- `flutter analyze`: 0 issues. `flutter test`: 30 passing (incl. RBAC matrix).

## [0.3.0] — 2026-06-28

### Added — Private Vault & Global Search (Phase 3)
- **Encrypted Vault** — client-side AES-256-CBC: files are encrypted on-device
  before upload; only ciphertext reaches Supabase Storage. Per-workspace master
  key lives in the OS keystore (`VaultKeyService`), never in the database.
  - `CryptoService` extended with `encryptBytes` / `decryptBytes` / `checksum`.
  - `VaultRepository` — folders (nested), upload (encrypt), download (decrypt),
    favorite, rename, move, trash/restore, secure delete (removes ciphertext +
    row), search over filename + OCR text.
  - `VaultLockController` — PIN setup/verify (salted SHA-256), biometric unlock,
    failed-attempt counter, explicit lock; `VaultGate` shows lock vs browser.
  - Vault UI: lock screen, breadcrumb browser, grid/list, folders, multi-file
    upload (file_picker), favorites & trash views, multi-select bulk trash, and
    an in-memory decrypting preview (image / text) with share & secure delete.
- **Global Search** — parallel ILIKE across Projects, Skills, Experience,
  Education, Certificates, Achievements, Blogs and Vault metadata, merged into
  one result list that deep-links to the section.
- Both sections wired into the shell and marked live.

### Database
- `0009_vault.sql` (additive): nestable `vault_categories` (parent_id), enriched
  `vault_files` (folder_id, original_name, extension, doc_category, tags,
  is_favorite, ocr_text, checksum) + trigram search indexes.

### Dependencies (additive only)
- `file_picker` (file selection), `share_plus` (share decrypted files/exports).

### Quality
- `flutter analyze`: 0 issues. `flutter test`: 24 passing (incl. AES round-trip
  + PIN security tests).

## [0.2.0] — 2026-06-28

### Added — CMS Engine & First Verticals (Phase 2)
- Generic CMS engine reused by every section:
  - `CmsEntity`, `CmsRepository`, `QueryParams`/`PageResult` (shared/domain).
  - `CmsRemoteDataSource` + `BaseCmsRepository` — full lifecycle in one place
    (create, edit, soft/hard delete, duplicate, archive, restore, publish,
    unpublish, visibility, pin, feature, reorder, bulk, realtime watch, version
    snapshots).
  - `CmsListController` + `CmsListState` — list UI state (search, filter, sort,
    pagination, bulk selection) and all actions, implemented once.
- Workspace context (`features/workspace`): resolves the active tenant + role.
- Dashboard (`features/dashboard`): data-driven liquid-glass sidebar from a
  `CmsSection` registry, responsive shell (sidebar/desktop, drawer/phone), and a
  home dashboard with live metrics (counts, profile completion, scores,
  visitors, activity) computed in `DashboardRepository`.
- Projects vertical (full): entity, repository, controller, list with infinite
  scroll, search, status filters, bulk actions, editor (auto-slug, tags, tech
  stack), and per-item lifecycle actions.
- Skills vertical (full): proves engine reuse (`titleColumn: 'name'`).
- Version history viewer (`features/version_history`).
- Reusable components: empty state, confirm dialog, responsive app sheet,
  text/tags inputs, status badge, search bar, lifecycle action menu, stat card.

### Database
- `0007_cms_columns.sql` (additive): standardizes `is_pinned`, `is_featured`,
  `position` across content tables; folds `projects.featured` into `is_featured`;
  adds ordering + trigram search indexes.

### Quality
- `flutter analyze`: 0 issues. `flutter test`: 15 passing.

## [0.1.0] — 2026-06-28

### Added — Foundation (Phase 1)
- Multi-platform Flutter scaffold (Android, iOS, Web, Windows, macOS, Linux).
- Enterprise clean-architecture folder structure with 24 isolated feature
  modules (data/domain/presentation).
- Dependency manifest (`pubspec.yaml`) with per-package justifications.
- Core layer:
  - Environment config (`AppEnvironment`, `EnvConfig`) via dotenv.
  - Dependency injection with GetIt (`configureDependencies`).
  - Networking: `DioClient` with auth/retry/logging interceptors, `NetworkInfo`.
  - Error handling: sealed `Failure`s, `AppException`s, `ErrorMapper`,
    `Result<T>`.
  - Storage: secure storage, Hive-backed cache with TTL, cache policy.
  - Security: `CryptoService` (PIN hash + AES vault), `BiometricService`,
    `SessionManager`.
  - Logging facade, constants, extensions, validators, debouncer.
  - Routing with GoRouter + auth-state refresh stream.
- Design system: spacing/radii/elevation/motion/curves/opacity/blur/breakpoint/
  typography tokens; data-driven theme engine with 5 built-in variants
  (Glass, Liquid Glass, Dark Glass, Minimal, Professional); glass container,
  responsive layout, generic loading and snackbar components.
- Infrastructure adapters: Supabase service (PKCE auth, Postgres, storage,
  realtime), Firebase service (Crashlytics global error sink).
- Backend: full multi-tenant Postgres schema (UUID + audit columns + soft
  delete), enums, `updated_at` triggers, new-user provisioning, default-deny
  RLS, storage buckets with per-tenant policies, system-theme seed.
- Tooling & docs: strict `very_good_analysis`, GitHub Actions CI, README,
  ARCHITECTURE, ROADMAP, PROJECT_MEMORY, CONTRIBUTING.

### Quality
- `flutter analyze`: 0 issues. `flutter test`: passing.

[Unreleased]: https://example.com/portfolio-os/compare/v0.1.0...HEAD
[0.1.0]: https://example.com/portfolio-os/releases/tag/v0.1.0
