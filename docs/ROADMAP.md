# PortfolioOS — Roadmap

Delivery is phased across four prompts. Each phase builds strictly on the
previous one without rework.

## Phase 1 — Foundation & Architecture ✅ (this prompt, ~25%)

- [x] Multi-platform Flutter scaffold (Android/iOS/Web/Desktop).
- [x] Clean architecture folder structure (24 feature modules).
- [x] Dependency manifest with justifications.
- [x] Core: config/env, DI, networking + interceptors, error/result, cache,
      security (crypto, biometrics, session), logging, routing.
- [x] Design system: tokens, data-driven theme engine, glass components,
      responsive layout.
- [x] Supabase: schema, enums, triggers, RLS, storage buckets, seed.
- [x] Tooling: strict lint, build_runner, CI, docs.

## Phase 2 — Authentication & Workspace (~50%)

- [ ] Auth feature: email/password, OTP, magic link, forgot password.
- [ ] PIN + biometric lock screen; remember-me; secure logout.
- [ ] Role-based access (Owner/Admin/Editor/Viewer/Guest) end-to-end.
- [ ] Workspace switching, members, invitations.
- [ ] Profile management.
- [ ] Auth-aware routing guards replacing the foundation redirect.

## Phase 3 — Core Content Modules (~75%)

- [ ] Dashboard shell + navigation.
- [ ] Projects (+ media, stats), Experience, Education, Skills,
      Certificates, Achievements.
- [ ] Portfolio + sections (the publishable site model).
- [ ] CMS editing surfaces; generic forms, sheets, dialogs.
- [ ] Resume + versions; version history.
- [ ] Media gallery with upload pipeline.

## Phase 4 — Advanced, SaaS & Launch (~100%)

- [ ] Blog, SEO, GEO modules.
- [ ] Private Vault (encrypted) UX.
- [ ] Analytics dashboards; notifications (FCM) center.
- [ ] Theme studio (custom themes), settings.
- [ ] Search across the workspace.
- [ ] SaaS: billing/plans, public portfolio rendering, onboarding.
- [ ] Hardening: performance budgets, offline sync, e2e tests, release pipeline.

## Non-functional targets

- 60 FPS minimum; fast cold start.
- `flutter analyze` 0 issues; meaningful test coverage on domain + data.
- Accessibility-compliant components.
