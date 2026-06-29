# PortfolioOS — Environment Setup

## Prerequisites
- Flutter stable (≥ 3.32), Dart ≥ 3.8
- A Supabase project, a Firebase project
- Supabase CLI (for migrations), Xcode/Android SDK as needed

## 1. Configure environment
```bash
cp .env.example .env
```
Fill in `SUPABASE_URL`, `SUPABASE_ANON_KEY`. Other keys (timeouts, session
timeout, feature flags) have safe defaults. `.env` is git-ignored.

`EnvConfig.fromDotEnv()` parses these; `APP_ENV` selects
development/staging/production.

## 2. Install & generate
```bash
flutter pub get
flutter gen-l10n                                   # localizations (en/hi/es)
dart run build_runner build --delete-conflicting-outputs   # when codegen is used
```

## 3. Backend
```bash
supabase start          # local stack
supabase db reset       # apply migrations 0001..0010 + seed.sql
```

## 4. Firebase
```bash
flutterfire configure   # generates firebase_options.dart (git-ignored)
```
Until configured, Firebase init is non-fatal so local dev still boots.

## 5. Run
```bash
flutter run -d chrome          # web
flutter run -d <device>        # mobile/desktop
```

## Environment separation
- `development` — local Supabase, verbose logging, Crashlytics collection off.
- `staging` — staging Supabase project, Crashlytics on.
- `production` — production project, minimal logging, Crashlytics + Analytics on.

Use `--dart-define=APP_ENV=...` or separate `.env` files per environment; the
recommended pattern is one Supabase/Firebase project per environment.
