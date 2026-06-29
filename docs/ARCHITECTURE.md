# PortfolioOS — Architecture

This document defines the engineering rules every contributor (human or agent)
must follow. The goal: a foundation where any future feature fits perfectly and
the system scales from one user to millions.

## 1. Principles

- **Clean Architecture** with a strict, one-way dependency rule.
- **SOLID, DRY, KISS, Separation of Concerns.**
- **Multi-tenant from day one.** Nothing is ever built "for one user".
- **No magic values.** Numbers/strings live in tokens or constants.
- **Fail at the boundary.** Exceptions are caught in the data layer and mapped
  to typed `Failure`s; the UI only ever sees `Result<T>`.

## 2. Layers

```
┌─────────────────────────────────────────────────────────────┐
│ Presentation   pages · widgets · controllers · UI state      │
│        depends on ↓ (domain only)                            │
│ Domain         entities · repository interfaces · use cases  │
│        depends on ↓ (nothing concrete)                       │
│ Data           datasources · DTO models · repo impls         │
└─────────────────────────────────────────────────────────────┘
        Core · Shared · Infrastructure  (cross-cutting, injected)
```

- **Presentation** may depend on Domain only. It calls **use cases**, never
  repositories or datasources directly.
- **Domain** is pure Dart: entities, `UseCase` contracts, and repository
  *interfaces*. It depends on nothing concrete (no Flutter, no Supabase).
- **Data** implements domain repositories using datasources (remote =
  Supabase/Dio, local = Hive/secure storage). It maps DTOs ↔ entities and
  exceptions → failures.
- **Core / Shared / Infrastructure** are injected via `get_it`; features depend
  on their abstractions, not implementations.

### Feature anatomy

```
features/<feature>/
├── data/
│   ├── datasources/      # remote + local data access
│   ├── models/           # DTOs (freezed + json_serializable)
│   └── repositories/     # implements domain repository
├── domain/
│   ├── entities/         # business objects (implement BaseEntity)
│   ├── repositories/     # abstract interfaces
│   └── usecases/         # one action per use case
└── presentation/
    ├── pages/            # routed screens
    ├── widgets/          # feature-local widgets
    ├── controllers/      # Riverpod notifiers
    └── state/            # immutable UI state models
```

**Feature isolation:** a feature must not import another feature's internals.
Cross-feature needs are expressed through `shared/` or a domain interface.

## 3. Data flow

```
Widget → Controller (Riverpod) → UseCase → Repository (interface)
   → RepositoryImpl → DataSource (Supabase/Dio/Hive)
   ← Result<Entity> ← maps DTO→Entity & Exception→Failure ←
```

The repository decides caching (see §6). Controllers expose `AsyncValue`/state
to widgets and never contain business rules.

## 4. Error handling

- `core/error/exceptions.dart` — low-level (data layer only).
- `core/error/error_mapper.dart` — single classification choke-point.
- `core/error/failures.dart` — sealed `Failure` hierarchy crossing boundaries.
- `core/result/result.dart` — `Result<T>` = `Success | ResultFailure`.

Uncaught errors → `AppLogger` + Firebase Crashlytics (wired in `bootstrap`).

## 5. State management (Riverpod)

Separate concerns into distinct providers:
- **UI state** (form/toggles), **business state** (entities), **remote state**
  (`AsyncValue` from repositories), **cache state**, **loading/error**.
- No global mutable singletons. Providers are scoped and overridable in tests.

## 6. Caching (multi-layer)

1. **Memory** (provider lifetime).
2. **Local** (Hive, TTL envelope via `CacheEntry`/`CachePolicy`).
3. **Remote** (Supabase).

Default policy is *stale-while-revalidate*: return cached data instantly, then
refresh in the background. Secrets never enter Hive — only `SecureStorage`.

## 7. Networking

- Supabase SDK manages its own transport.
- `DioClient` handles custom Edge Function calls with **auth**, **retry**
  (idempotent + exponential backoff), and **logging** interceptors, plus
  timeout handling and token refresh.
- `NetworkInfo` provides real reachability for offline UX.

## 8. Security

- PKCE auth; tokens only in OS keystore (`SecureStorageService`).
- RLS default-deny; tenant isolation by `workspace_id`; RBAC via
  `workspace_role` and `has_workspace_role`.
- `CryptoService` — salted PIN hashing + AES-256 vault encryption.
- `SessionManager` — idle timeout → auto logout. `BiometricService` — unlock.

## 9. Theming

`ThemePalette` (data) → `AppTheme.fromPalette` → `ThemeData` + `AppGlassTheme`
extension. Variants are data; custom themes load from the `themes` table. No
widget references hard-coded colors.

## 10. Conventions

- **Imports:** relative within `lib/`; `package:` for third-party.
- **Naming:** files `snake_case`, types `PascalCase`, members `camelCase`.
- **Generated files** (`*.g.dart`, `*.freezed.dart`) are git-ignored and rebuilt
  via `build_runner`.
- **Tests** mirror `lib/` under `test/`; mock with `mocktail`.
- **Lint:** `very_good_analysis`, strict casts/inference/raw-types. Keep
  `flutter analyze` at **0 issues**.
