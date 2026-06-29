<div align="center">

# 🪐 PortfolioOS

### Your Digital Identity. Beautifully Managed.

A production-grade, **multi-tenant Portfolio CMS SaaS** built with Flutter & Supabase — featuring a Liquid-Glass design system, an encrypted private Vault, role-based access control, and a fully data-driven theme engine.

<br/>

![Flutter](https://img.shields.io/badge/Flutter-3.32-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.8-0175C2?logo=dart&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-Postgres%20%7C%20Auth%20%7C%20Storage-3ECF8E?logo=supabase&logoColor=white)
![Riverpod](https://img.shields.io/badge/State-Riverpod-5C6BC0)
![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20iOS%20%7C%20Web%20%7C%20Desktop-blue)
![Lint](https://img.shields.io/badge/Lint-very__good__analysis-success)
![Tests](https://img.shields.io/badge/Tests-30%20passing-brightgreen)
![License](https://img.shields.io/badge/License-Proprietary-lightgrey)

</div>

---

## 📑 Table of Contents

1. [Overview](#-overview)
2. [Screenshots](#-screenshots)
3. [Key Features](#-key-features)
4. [Tech Stack](#-tech-stack)
5. [Architecture](#-architecture)
6. [Multi-Tenant Data Model](#-multi-tenant-data-model)
7. [Data Flow](#-data-flow)
8. [Prerequisites — Install From Scratch](#-prerequisites--install-from-scratch)
9. [Getting Started (Step by Step)](#-getting-started-step-by-step)
10. [Building Release Artifacts](#-building-release-artifacts)
11. [Project Structure](#-project-structure)
12. [Testing](#-testing)
13. [Security Model](#-security-model)
14. [Documentation](#-documentation)
15. [Roadmap](#-roadmap)
16. [Troubleshooting](#-troubleshooting)
17. [Contributing](#-contributing)
18. [License](#-license)

---

## 🌌 Overview

PortfolioOS is **not** a single portfolio site — it's a **Portfolio Management Operating System**: a SaaS platform where every user owns one or more **workspaces**, and each workspace owns its portfolio, projects, resume, vault, blog, analytics, SEO, members, and more.

It is architected to scale from **one user to millions** with zero rewrites:

- 🧱 **Enterprise Clean Architecture** (Presentation → Domain → Data + Core/Shared/Infrastructure)
- 🔒 **Multi-tenant by design** — every row is `workspace_id`-scoped and protected by Postgres **Row Level Security**
- 🎨 **Data-driven Theme Engine** + **Liquid-Glass** design system
- 🗄️ **Encrypted Vault** — client-side **AES-256**; only ciphertext ever leaves the device
- 🧩 **Generic CMS Engine** — every content section reuses one lifecycle (create/edit/publish/version/pin/feature/reorder)

> **Project status:** core platform complete (4 build phases). `flutter analyze` → **0 issues**, `flutter test` → **30 passing**. Authentication UI and a few sections are intentionally scaffolded — see the [Roadmap](#-roadmap).

---

## 🖼️ Screenshots

> _Add your screenshots to `docs/screenshots/` and they'll render here._

| Dashboard | CMS Section | Vault | Settings |
|:---:|:---:|:---:|:---:|
| ![Dashboard](docs/screenshots/dashboard.png) | ![Projects](docs/screenshots/projects.png) | ![Vault](docs/screenshots/vault.png) | ![Settings](docs/screenshots/settings.png) |

<div align="center"><sub>The entire UI uses the Glass / Liquid-Glass design system with soft gradients, blur and floating cards.</sub></div>

---

## ✨ Key Features

### 🧠 CMS & Content
- 📊 **Live Dashboard** — profile completion, portfolio/SEO/GEO scores, visitors, activity — all computed from real data
- 🚀 **Projects, Experience, Education, Skills, Certificates, Achievements** — full CRUD with:
  - Create · Edit · Delete · Duplicate · Archive · Restore · Publish · Draft
  - Visibility · Ordering · Pin · Feature · **Version History** · Search · Filters · **Bulk actions**
- 🔁 **One generic CMS engine** powers every section (DRY to the core)

### 🔐 Private Vault (Apple Files / 1Password feel)
- 🔒 Client-side **AES-256-CBC** encryption — only ciphertext is uploaded
- 🔑 Per-workspace master key in the OS keystore (never in the DB)
- 👆 **PIN + Biometric** lock, failed-attempt counter
- 📁 Nested folders · favorites · trash · multi-file upload · in-app decrypting preview · secure delete

### 👥 SaaS & Teams
- 🏢 **Multi-tenant workspaces** with a workspace switcher
- 🛡️ **RBAC** — Owner · Super Admin · Admin · Manager · Editor · Content Writer · Viewer · Guest
- ✉️ Invite members · change roles · remove · **transfer ownership**

### 🎨 Experience
- 🌗 **Theme engine** — Glass · Liquid Glass · Dark Glass · Minimal · Professional (data-driven, installable)
- ♿ **Accessibility** — reduced motion · high contrast · dynamic text scaling
- 🌐 **Localization** — English · हिन्दी · Español (extensible)
- 🔎 **Global Search** across every section + vault metadata

---

## 🧰 Tech Stack

| Layer | Technology | Why |
|---|---|---|
| **Framework** | Flutter (stable) | One codebase: Android · iOS · Web · Windows · macOS · Linux |
| **State** | Riverpod | Compile-safe, testable, no global mutable state |
| **Routing** | GoRouter | Declarative, deep-link & guard friendly |
| **DI** | GetIt + Injectable | Service locator for infrastructure |
| **Models** | Freezed + json_serializable | Immutable models & codegen |
| **Backend** | Supabase | Postgres · Auth (PKCE) · Storage · Realtime |
| **Telemetry** | Firebase | Crashlytics · Analytics · Cloud Messaging |
| **Networking** | Dio | Interceptors: auth · retry · logging |
| **Local** | Hive CE · Secure Storage | TTL cache + OS-keystore secrets |
| **Security** | crypto · encrypt · local_auth | AES-256 Vault · PIN hashing · biometrics |
| **Lint** | very_good_analysis | Strict, enterprise rules |

---

## 🏛 Architecture

PortfolioOS follows **Enterprise Clean Architecture** with a strict, one-way dependency rule.

```mermaid
flowchart TD
    subgraph Presentation
        UI["Pages & Widgets"] --> CTRL["Riverpod Controllers"]
    end
    subgraph Domain
        UC["Use Cases"] --> REPOI["Repository Interfaces"]
        ENT["Entities"]
    end
    subgraph Data
        REPO["Repository Impl"] --> DS["Data Sources"]
        DTO["DTO Models"]
    end
    subgraph CrossCutting["Core · Shared · Infrastructure"]
        CORE["Config · DI · Network · Errors · Security"]
        INFRA["Supabase · Firebase"]
    end

    CTRL --> UC
    UC --> REPOI
    REPO -. implements .-> REPOI
    REPO --> INFRA
    CTRL -.uses.-> CORE

    style Presentation fill:#5B6CFF22,stroke:#5B6CFF
    style Domain fill:#00C2D122,stroke:#00C2D1
    style Data fill:#8C7BFF22,stroke:#8C7BFF
    style CrossCutting fill:#30A46C22,stroke:#30A46C
```

**Rules:** features never import each other directly; communication is through domain interfaces. Errors are caught in the data layer and mapped to typed `Failure`s — the UI only ever sees `Result<T>`.

---

## 🗃 Multi-Tenant Data Model

Every content row is scoped to a **workspace** (the tenant boundary) and protected by Row Level Security.

```mermaid
erDiagram
    USERS ||--o{ WORKSPACE_MEMBERS : "belongs to"
    WORKSPACES ||--o{ WORKSPACE_MEMBERS : "has"
    USERS ||--|| PROFILES : "has"
    WORKSPACES ||--o{ PROJECTS : owns
    WORKSPACES ||--o{ EXPERIENCE : owns
    WORKSPACES ||--o{ SKILLS : owns
    WORKSPACES ||--o{ VAULT_FILES : owns
    WORKSPACES ||--o{ VERSION_HISTORY : tracks
    VAULT_CATEGORIES ||--o{ VAULT_FILES : "contains"

    WORKSPACES {
        uuid id PK
        text name
        uuid owner_id FK
        text plan
    }
    WORKSPACE_MEMBERS {
        uuid id PK
        uuid workspace_id FK
        uuid user_id FK
        enum role
    }
    PROJECTS {
        uuid id PK
        uuid workspace_id FK
        text title
        enum status
        enum visibility
    }
```

Every table also carries: `created_at`, `updated_at`, `created_by`, `updated_by`, `deleted_at`, `status`, `visibility`.

---

## 🔄 Data Flow

```mermaid
sequenceDiagram
    participant W as Widget
    participant C as Controller (Riverpod)
    participant U as UseCase
    participant R as Repository
    participant S as Supabase (RLS)

    W->>C: user action
    C->>U: call(params)
    U->>R: list / create / update
    R->>S: query (always eq workspace_id)
    S-->>R: rows (RLS-filtered)
    R-->>U: Result<Entity>  (exceptions → Failure)
    U-->>C: Result<T>
    C-->>W: AsyncValue (loading / data / error)
```

---

## 🧱 Prerequisites — Install From Scratch

You need **Flutter**, **Git**, an editor, and platform toolchains. Pick your OS.

### 1) Install Flutter SDK

```mermaid
flowchart LR
    A[Install Git] --> B[Install Flutter SDK]
    B --> C[Add flutter/bin to PATH]
    C --> D[flutter doctor]
    D --> E[Fix any ✗ items]
    E --> F[Ready ✅]
```

- **Windows**
  1. Install [Git for Windows](https://git-scm.com/download/win).
  2. Download the Flutter SDK zip from <https://docs.flutter.dev/get-started/install/windows>.
  3. Extract to e.g. `C:\src\flutter` (avoid paths with spaces / `Program Files`).
  4. Add `C:\src\flutter\bin` to your **PATH** (System Environment Variables).
- **macOS**
  ```bash
  brew install --cask flutter      # or download the zip
  ```
- **Linux**
  ```bash
  sudo snap install flutter --classic
  ```

Verify:
```bash
flutter --version      # expect Flutter 3.32.x / Dart 3.8.x
flutter doctor         # resolve every ✗ before continuing
```

### 2) Platform toolchains
- **Android:** install **Android Studio** → SDK + Platform-Tools + an emulator (or enable USB debugging on a device). Accept licenses: `flutter doctor --android-licenses`.
- **iOS/macOS (Apple only):** install **Xcode** + CocoaPods (`sudo gem install cocoapods`).
- **Web:** Chrome (already supported by Flutter).

### 3) Backend tooling
- **Supabase account** + the [Supabase CLI](https://supabase.com/docs/guides/cli): `npm i -g supabase` (or `brew install supabase/tap/supabase`).
- **Firebase account** + FlutterFire CLI: `dart pub global activate flutterfire_cli`.

---

## 🚀 Getting Started (Step by Step)

### Step 1 — Clone the repository
```bash
git clone https://github.com/amangovindrao/portfolio_app_yashit.git
cd portfolio_app_yashit
```

### Step 2 — Configure environment variables
```bash
# Windows (PowerShell)
Copy-Item .env.example .env
# macOS / Linux
cp .env.example .env
```
Open `.env` and fill in your Supabase project values (find them in **Supabase → Project Settings → API**):
```dotenv
SUPABASE_URL=https://YOUR-PROJECT.supabase.co
SUPABASE_ANON_KEY=YOUR-ANON-KEY
```
> 🔒 `.env` is **git-ignored** — never commit real secrets. The anon key is safe to ship in the app; the service-role key must never be used in the client.

### Step 3 — Install dependencies & generate code
```bash
flutter pub get
flutter gen-l10n                                           # localizations (en/hi/es)
dart run build_runner build --delete-conflicting-outputs  # when codegen is used
```

### Step 4 — Set up the Supabase backend
```bash
supabase login
supabase link --project-ref YOUR-PROJECT-REF
supabase db push      # applies migrations 0001 → 0010
# (local dev alternative)
supabase start && supabase db reset   # local Postgres + migrations + seed
```
This creates all tables, enums, triggers, **Row Level Security** policies, storage buckets and seeds the system themes.

### Step 5 — Configure Firebase (optional but recommended)
```bash
flutterfire configure
```
Generates `lib/firebase_options.dart` (git-ignored) + platform config. Until you run this, Firebase init is **non-fatal**, so the app still boots.

### Step 6 — Run the app
```bash
flutter run -d chrome           # web
flutter run -d windows          # desktop
flutter run                     # connected phone / emulator
```

```mermaid
flowchart LR
    S([Splash]) --> D([/dashboard])
    D --> CMS["CMS Shell — sidebar + sections"]
    CMS --> DASH[Dashboard]
    CMS --> PROJ[Projects]
    CMS --> VAULT[Vault 🔒]
    CMS --> WS[Workspace]
    CMS --> SET[Settings]
```

> The app auto-routes **Splash → `/dashboard` (CMS Shell)**. Use the glass **sidebar** (desktop/tablet) or the **drawer** (phone) to access every section.

---

## 📦 Building Release Artifacts

### Quick (debug-signed) APK
```bash
flutter build apk --release
# → build/app/outputs/flutter-apk/app-release.apk
```

### Production App Bundle (Play Store) — with real signing
1. Create an upload keystore:
   ```bash
   keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Create `android/key.properties` (git-ignore it):
   ```properties
   storePassword=********
   keyPassword=********
   keyAlias=upload
   storeFile=../upload-keystore.jks
   ```
3. Wire the release `signingConfig` in `android/app/build.gradle.kts` to read `key.properties`.
4. Build (obfuscated):
   ```bash
   flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
   # → build/app/outputs/bundle/release/app-release.aab
   ```

### Web
```bash
flutter build web --release      # → build/web
```

### App icon (already configured)
A custom launcher icon lives at `assets/images/logo.png`. Regenerate icons after changing it:
```bash
dart run flutter_launcher_icons
```

---

## 🗂 Project Structure

```text
lib/
├── main.dart                 # entry → bootstrap()
├── bootstrap.dart            # startup pipeline (env, storage, SDKs, DI)
├── app/                      # root widget, router host, providers, views
├── core/                     # cross-cutting foundation
│   ├── auth/                 # Permission + RbacPolicy
│   ├── config/ constants/ di/ error/ result/ usecase/
│   ├── network/ storage/ security/ logging/ router/ extensions/ utils/
├── design_system/
│   ├── tokens/               # spacing, radii, motion, blur, breakpoints…
│   ├── theme/                # palettes + data-driven ThemeData
│   └── components/           # glass, feedback, inputs, sheets, layout
├── shared/                   # CmsEntity, CmsRepository, generic engine
└── features/                 # 24 isolated feature modules
    ├── dashboard/ projects/ experience/ education/ skills/
    ├── certificates/ achievements/ vault/ search/ workspace/
    ├── profile/ settings/ version_history/ …  (data / domain / presentation)
supabase/migrations/          # 0001 → 0010 (schema, RLS, storage, RBAC)
docs/                         # ARCHITECTURE, SECURITY, CMS_GUIDE, …
test/                         # unit + security tests
```

---

## 🧪 Testing

```bash
flutter test                 # all tests (30 passing)
flutter test --coverage      # with lcov
flutter analyze              # 0 issues (very_good_analysis, strict)
dart format .
```

Suites: `test/cms/` (query/entity mapping), `test/security/` (AES-256 round-trip, PIN hashing, RBAC matrix). See [`docs/TESTING_GUIDE.md`](docs/TESTING_GUIDE.md).

---

## 🛡 Security Model

- **Auth:** Supabase PKCE; tokens stored **only** in the OS keystore.
- **Authorization:** default-deny **RLS** on every table; `workspace_id` isolation; RBAC mirrored in the UI via `PermissionGuard` (RLS is the real boundary).
- **Vault:** on-device **AES-256**; per-workspace key in the keystore; per-file IV; SHA-256 checksum; secure delete.
- **Secrets:** `.env`, keystores and Firebase files are git-ignored.

Full details: [`docs/SECURITY.md`](docs/SECURITY.md).

---

## 📚 Documentation

| Doc | What's inside |
|---|---|
| [ARCHITECTURE.md](docs/ARCHITECTURE.md) | Layers, data flow, conventions |
| [DATABASE_SCHEMA.md](docs/DATABASE_SCHEMA.md) | Tables, migrations, indexes |
| [SECURITY.md](docs/SECURITY.md) | Auth, RLS, encryption |
| [CMS_GUIDE.md](docs/CMS_GUIDE.md) | How to add a new section (~5 files) |
| [THEME_GUIDE.md](docs/THEME_GUIDE.md) | Theme engine + templates |
| [API_DOCUMENTATION.md](docs/API_DOCUMENTATION.md) | Repository & data access API |
| [ENVIRONMENT_SETUP.md](docs/ENVIRONMENT_SETUP.md) | Dev environments |
| [DEPLOYMENT.md](docs/DEPLOYMENT.md) | CI/CD, builds, custom domains |
| [TESTING_GUIDE.md](docs/TESTING_GUIDE.md) | Test pyramid |
| [VERSIONING_GUIDE.md](docs/VERSIONING_GUIDE.md) | SemVer + content versions |
| [AI_GUIDE.md](docs/AI_GUIDE.md) | AI integration contract |
| [PROJECT_MEMORY.md](docs/PROJECT_MEMORY.md) | Living decisions & context |

---

## 🗺 Roadmap

- [x] Foundation, design system, theme engine, Clean Architecture
- [x] Generic CMS engine + content sections
- [x] Encrypted Vault + Global Search
- [x] RBAC, team management, settings, accessibility, localization
- [ ] **Authentication UI** (email/password, OTP, magic link, lock screen)
- [ ] AI Assistant chat (Edge-Function proxied)
- [ ] Gallery · Blog · SEO · GEO · Analytics screens
- [ ] Public portfolio website (Next.js) + custom domains
- [ ] Offline-first sync engine

See [`docs/ROADMAP.md`](docs/ROADMAP.md).

---

## 🩹 Troubleshooting

| Problem | Fix |
|---|---|
| `minSdkVersion` error on build | `minSdk` is set to **23** in `android/app/build.gradle.kts` (required by Supabase/Firebase). |
| App boots but lists are empty | Set real `SUPABASE_URL`/`SUPABASE_ANON_KEY` in `.env`, run `supabase db push`, and sign in (auth UI is on the roadmap). |
| Kotlin metadata warning during APK build | Non-fatal; the APK still builds. Pin the Kotlin Gradle plugin to silence it. |
| Localization classes not found | Run `flutter gen-l10n`. |
| Firebase errors locally | Run `flutterfire configure`, or ignore — init is non-fatal in dev. |

---

## 🤝 Contributing

See [`CONTRIBUTING.md`](CONTRIBUTING.md). In short: branch off `main` (`feat/…`, `fix/…`), use Conventional Commits, keep `flutter analyze` at 0 issues, and update `docs/PROJECT_MEMORY.md` for significant decisions.

---

## 📄 License

Proprietary — © PortfolioOS. All rights reserved.

<div align="center"><sub>Built with Flutter & Supabase · Designed with the Liquid-Glass design system.</sub></div>
