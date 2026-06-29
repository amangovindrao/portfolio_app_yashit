# Contributing to PortfolioOS

Thanks for building PortfolioOS. Consistency keeps the foundation strong.

## Branch strategy

We use **trunk-based development with short-lived branches**.

- `main` — always releasable. Protected; no direct pushes.
- `develop` — optional integration branch for larger efforts.
- Working branches off `main` (or `develop`):
  - `feat/<scope>-<short-desc>` — new feature
  - `fix/<scope>-<short-desc>` — bug fix
  - `chore/<desc>`, `docs/<desc>`, `refactor/<scope>`, `test/<scope>`

Example: `feat/auth-magic-link`, `fix/cache-ttl-expiry`.

Branches are deleted after merge. Rebase onto the latest `main` before opening a
PR.

## Commits — Conventional Commits

```
<type>(<scope>): <summary>

[body]
[footer]
```

Types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`,
`ci`, `chore`. Example: `feat(projects): add project media upload`.

## Pull requests

- Keep PRs focused and small. Title ≤ 70 chars.
- Description must include: **summary**, **what was tested**, **blocked items**.
- CI must be green: `flutter analyze` (0 issues), `flutter test`, `dart format`.
- Update `docs/PROJECT_MEMORY.md` when you make a significant decision.
- No commented-out code. No magic numbers/strings. Reuse generic components.

## Code style

- Run `dart format .` before committing.
- Follow [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md): layer boundaries,
  feature isolation, errors-as-values, tokens/constants over literals.
- Generated files are not committed (see `.gitignore`); regenerate with:

  ```bash
  dart run build_runner build --delete-conflicting-outputs
  ```

## Tests

- Unit-test domain and data layers; widget-test reusable components.
- Mock with `mocktail`. Mirror `lib/` structure under `test/`.

## Database changes

- Migrations are **additive** and ordered under `supabase/migrations/`.
- Every new table must follow the standard column convention (UUID + audit +
  `workspace_id`) and ship with RLS policies.
