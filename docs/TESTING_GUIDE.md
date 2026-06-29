# PortfolioOS — Testing Guide

## Run
```bash
flutter test                 # all tests
flutter test --coverage      # with lcov
flutter test test/security   # a folder
```

## Layout
Tests mirror `lib/` under `test/`. Current suites:
- `test/cms/` — `QueryParams`/`PageResult`, entity mapping & date serialization.
- `test/security/` — AES-256 byte round-trip, PIN hashing, RBAC permission
  matrix, role wire-name mapping.
- `test/widget_test.dart` — `Result`, `WorkspaceRole`.

## What to test per layer
- **Domain**: pure logic — entities (`fromMap`/`toMap`/`copyWith`), `RbacPolicy`,
  `QueryParams`. No mocks needed.
- **Data**: repositories with a mocked `SupabaseService` (use `mocktail`);
  assert query shape and error→`Failure` mapping via `ErrorMapper`.
- **Presentation**: controllers with `ProviderContainer` + overridden
  repository providers; widget tests with `ProviderScope` overrides.
- **Security**: encryption round-trips, wrong-key failure, permission checks.

## Test types (per the project standard)
- **Unit** — domain + data.
- **Widget** — reusable components and screens (pump with `ProviderScope`).
- **Golden** — render key glass components and compare; store goldens under
  `test/golden/` and run `flutter test --update-goldens` to refresh.
- **Integration** — `integration_test/` flows (auth → workspace → CRUD →
  vault) run on a device/emulator.
- **Repository** — mocked Supabase client.
- **Performance** — `flutter run --profile` + DevTools; assert 60 FPS on lists
  (virtualized via `ListView.builder`) and cold start < 2s.
- **Accessibility** — semantics + `meetsGuideline(textContrastGuideline)` in
  widget tests; verify reduced-motion/high-contrast/text-scale honor settings.

## Conventions
- Mock with `mocktail`. Keep tests deterministic (inject clock/uuid where it
  matters). Keep `flutter analyze` at 0 issues — CI fails otherwise.
