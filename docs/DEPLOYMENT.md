# PortfolioOS — Deployment

## Pipeline
CI (`.github/workflows/ci.yml`) runs on every push/PR: `pub get` →
`gen-l10n` → `dart format --set-exit-if-changed` → `flutter analyze` →
`flutter test --coverage`, then builds Web, Android and iOS (no-codesign).

## Build artifacts
```bash
flutter build web --release            # build/web
flutter build apk --release            # build/app/outputs/flutter-apk
flutter build appbundle --release      # Play Store
flutter build ios --release            # requires signing
flutter build macos --release
flutter build windows --release
```

## Web hosting / CDN
- Host `build/web` on any static host or Supabase Storage + a CDN.
- Enable long-lived caching for hashed assets; `index.html` no-cache.
- Use deferred loading + tree-shaking (default in release) for fast cold start.

## Supabase (per environment)
1. Create a project per environment (dev/staging/prod).
2. Apply migrations: `supabase db push` (or `db reset` locally).
3. Verify RLS is enabled on all tables and storage policies exist.
4. Configure scheduled logical backups (`supabase db dump`).

## Custom domains (architecture)
- `workspaces.settings` JSONB holds domain config (primary/secondary/subdomain).
- Verification: issue a TXT/CNAME challenge, store pending state, verify via a
  scheduled function, then mark verified. SSL is provisioned by the static host
  / CDN (e.g. automatic certificates). Wildcards are a future extension.

## Secrets
- Provide `SUPABASE_*` via CI/host environment, never committed.
- Firebase platform files and `firebase_options.dart` are generated at build
  time / provided as CI secrets.

## Release versioning
- Bump `version:` in `pubspec.yaml` (`x.y.z+build`) and update `CHANGELOG.md`.
- Tag `vX.Y.Z`; CI produces artifacts for attachment to the release.
