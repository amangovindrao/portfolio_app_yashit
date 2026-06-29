# PortfolioOS — Security

Security is enforced in depth: in the database (authoritative), in transport,
and on the device. The client is never trusted as the sole gatekeeper.

## Authentication
- Supabase Auth with the **PKCE** flow (`SupabaseService.initialize`).
- Tokens (access/refresh) are stored **only** in the OS keystore via
  `SecureStorageService` (Android EncryptedSharedPreferences / iOS Keychain
  `first_unlock`). They are never written to Hive, SharedPreferences or logs.
- `AuthInterceptor` attaches the bearer token and transparently refreshes on
  `401`. Logging redacts `authorization`, `apikey`, `cookie` headers.

## Authorization (multi-tenant)
- Every content row is scoped by `workspace_id`. **Row Level Security** is
  default-deny on every table (`0005_rls_policies.sql`).
- `is_workspace_member()` / `has_workspace_role()` are `SECURITY DEFINER`
  helpers used by policies; reads require membership, writes require role.
- App-side RBAC (`core/auth/permission.dart`) mirrors the server rules for UX
  (`PermissionGuard`) but is **not** the security boundary — RLS is.
- Roles: owner > super_admin > admin > manager > editor > content_writer >
  viewer > guest (`0010_roles_rbac.sql`). Ordinal order drives `has_workspace_role`.

## Vault encryption
- Files are encrypted **on-device** with AES-256-CBC (`CryptoService`) before
  upload; only ciphertext reaches Supabase Storage.
- Per-workspace master key is generated once and kept in the keystore
  (`VaultKeyService`) — never in the database or beside the files.
- Per-file random IV stored on the row (not secret). SHA-256 checksum for
  integrity. Secure delete removes the Storage object *and* the row.
- Access is gated by PIN (salted SHA-256) and/or biometrics with a
  failed-attempt counter (`VaultLockController`).

## Storage policies
- Buckets created in `0006_storage.sql`. Public buckets are world-readable but
  writable only by members of the workspace in the object path
  (`<workspace_id>/…`). `vault`, `documents`, `resumes` are members-only.

## Transport
- HTTPS only. `DioClient` enforces timeouts; `RetryInterceptor` retries only
  idempotent methods with exponential backoff. Bad-certificate errors are
  surfaced, never bypassed.

## Secrets
- No secrets in source. `.env` is git-ignored; `.env.example` is the template.
- `firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`
  are git-ignored.

## Dependency hygiene
- Pinned, well-known packages (see `pubspec.yaml`). Run `flutter pub outdated`
  and review advisories before upgrades.

## Reporting
- Report vulnerabilities privately to the maintainers; do not open public issues
  for security findings.
