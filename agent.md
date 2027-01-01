# Repository Ledger (`agent.md`) — PAI ASSISTANT

## Overview & Remote
- **Product:** PAI ASSISTANT — Local-First Autonomous AI Operating System
- **Tagline:** "Your Private AI. Your Business. Your Control." / "Think. Protect. Execute. Verify. Evolve."
- **Repository Root:** `F:\anti gravity\pai-assistant`
- **Git Branch:** `main`
- **GitHub Remote (`origin`):** `https://github.com/ayushkushwaha020/pai-assistant.git`
- **Public GitHub URL:** `https://github.com/ayushkushwaha020/pai-assistant`

## Creation & Maintainer Info
- **Created:** 2026-12-16 02:08:10 +0530
- **Maintainer / Author:** Ayush Kushwaha (`ayushkush880@gmail.com` / `@ayushkushwaha020`)

## Commit History
- **Frozen Version 1 Tag / Branch:** `v1.0.0` / `version-1` (`195a3674efb8f85e6b77b41072ffddb714d51be9`)
- **Total Commits (including OAuth, PR-CoPilot Reviewer & Game Zone):** 8
1. `a9debe95518c7607ff09a1eb1608f943fe6d02bc` | `2026-12-16 02:08:10 +0530` | `Ayush Kushwaha <ayushkush880@gmail.com>` | `feat: implement PAI ASSISTANT monorepo, EffectProof engine, agents, and UI`
2. `6c61df66055cbb258990d2c8a8cadbac98a92b39` | `2026-12-16 02:08:37 +0530` | `Ayush Kushwaha <ayushkush880@gmail.com>` | `docs: add root agent.md ledger and ignore tsbuildinfo`
3. `195a3674efb8f85e6b77b41072ffddb714d51be9` | `2026-12-16 02:11:11 +0530` | `Ayush Kushwaha <ayushkush880@gmail.com>` | `chore: seo fixes and update agent.md for GitHub upload`
4. `8a0ae6b892d29477a56f78f6866eac3398be75b4` | `2026-12-16 19:38:04 +0530` | `Ayush Kushwaha <ayushkush880@gmail.com>` | `feat(cp-01): enforce strict desktop launch auth and Windows DPAPI key sealing`
5. `773f2556bb698f1954e7e5e727e53d1bc10bffd9` | `2026-12-16 22:38:47 +0530` | `Ayush Kushwaha <ayushkush880@gmail.com>` | `feat(cp-02): integrate Serverpod 4.2.0 relay, pai_flutter companion, and desktop sync`
6. `c53d7fd732042e23d2a4becb76a17cd49b996c2b` | `2026-12-16 23:09:29 +0530` | `Ayush Kushwaha <ayushkush880@gmail.com>` | `chore(cp-02): link Serverpod Cloud (pai-assistant.serverpod.space) and configure Flutter API URL`
7. `2a1cd05` | `2027-01-01` | `Ayush Kushwaha <ayushkush880@gmail.com>` | `feat: enforce Serverpod auth gate, remove auto-seeded demo data, and add real GitHub repo/security scanner`
8. Latest commit: `feat: add GitHub & Google OAuth logins, PR-CoPilot multi-agent repo reviewer, and AYU.GAMES Game Zone`

## SEO Audit Summary
- Added full SEO, Open Graph, Twitter Card, favicon (`public/icon.svg`), preview card (`public/og-card.svg`), `public/robots.txt`, JSON-LD `SoftwareApplication` schema, and semantic `<noscript>` fallback in `desktop/index.html`.
- Configured explicit vendor bundle chunking (`vendor_react`, `vendor_charts`, `vendor_icons`) in `desktop/vite.config.ts`.

## Commands Used
- **Python Backend Setup:**
  - `uv venv backend\.venv --python 3.13`
  - `uv pip install --python backend\.venv\Scripts\python.exe -r backend\requirements.txt`
  - `backend\.venv\Scripts\alembic.exe revision --autogenerate -m "initial_pai_assistant_schema"`
  - `backend\.venv\Scripts\alembic.exe upgrade head`
- **Local Toolchains on `F:` Drive:**
  - Ollama `v0.40.22` extracted to `F:\.toolchains\ollama\ollama.exe`, model `qwen2.5:1.5b` stored in `F:\.data\ollama` (`OLLAMA_NO_CLOUD=1`, bound to `127.0.0.1:11434`)
  - Rust `1.100.1` (`rustc` & `cargo`) installed under `F:\.toolchains\rustup` & `F:\.toolchains\cargo`
  - Flutter `3.50.3` / Dart `3.14.3` installed at `F:\.toolchains\flutter\bin`; `serverpod_cli 4.2.0` (`PUB_CACHE=F:\.caches\pub`) + `serverpod_cloud_cli 1.7.0`
- **Serverpod & Flutter Companion (`serverpod/pai/`):**
  - `serverpod create pai` -> generated `pai_server`, `pai_client`, `pai_flutter`
  - `cd serverpod\pai\pai_server && serverpod generate && serverpod create-migration`
  - `cd serverpod\pai\pai_server && dart analyze && dart test` (4/4 passing)
  - `cd serverpod\pai\pai_flutter && flutter analyze && flutter test` (2/2 passing)
  - Live embedded PostgreSQL startup tested via `dart bin/main.dart --apply-migrations` (ports `8080`/`8082`)
- **Desktop Frontend:**
  - `cd desktop && npm install`
  - `cd desktop && npm test` (Vitest)
  - `cd desktop && npm run build` (`tsc -b && vite build`)
- **Testing & Research:**
  - `cd backend && .\.venv\Scripts\pytest.exe -v` (18/18 tests passing with live Ollama `qwen2.5:1.5b`, DPAPI auth, Serverpod relay, GitHub/Google OAuth PKCE, PR-CoPilot multi-agent reviewer, and AYU.GAMES Game Zone)
  - `backend\.venv\Scripts\python.exe research\run_experiments.py` (200 controlled benchmark rows in `research\experiment_results.csv`)

## Architecture & Key Symbols
- **Desktop Shell & UI (`desktop/`):** Tauri 2 Rust Native System Bridge (`desktop/src-tauri/src/lib.rs`: `BridgeState`, `get_bridge_status`, `get_desktop_launch_token`, `read_user_selected_file`, `list_permitted_workspace_files`) + React 19 / TypeScript / Tailwind CSS / Recharts UI across 16 primary sidebar views plus Studio & Portfolio views (`AppShell`, `CommandCenterPage`, `EffectProofPage`, `ApprovalsPage`, `ModelManagerPage`, `IntegrationsPage`, `DevicesPage`, `PortfolioReviewPage`, `GameZonePage`, etc.).
- **Local Backend (`backend/app/`):** FastAPI (`main.py`), SQLAlchemy 2.x + Alembic (`models/`), DPAPI + PBKDF2 + HMAC Auth & Injection Scanner (`core/security.py`), GitHub & Google OAuth/PKCE + `gh` CLI Login (`integrations/oauth_manager.py`, `integrations/github_client.py`), PR-CoPilot 3-Agent + 6-Factor Repo Reviewer (`integrations/pr_copilot_reviewer.py`), AYU.GAMES / RIFT Game Zone (`integrations/game_zone.py`), Local AI Router (`local_ai/client.py`, `local_ai/router.py`), Deterministic Policy Engine & Action Gateway (`permissions/policy.py`, `permissions/gateway.py`), EffectProof Engine (`effectproof/signer.py`, `effectproof/verifier.py`, `effectproof/engine.py`), Central Orchestrator + 7 Specialist Agents (`agents/`), Device Sync Gateway & Serverpod Relay (`devices/gateway.py`, `devices/serverpod_relay.py`).
- **Serverpod Cloud & Flutter Companion (`serverpod/pai/`):** `.spy.yaml` governance & GitHub models (`pai_github_credential` `serverOnly` table, `pai_github_connection`, `pai_github_repo`), auth-enforced `GovernanceEndpoint`, `CommandEndpoint`, and `GitHubEndpoint` (`pai_server`), generated `pai_client`, and login-gated Flutter Web/Mobile companion (`SignInScreen` + `PaiHomeShell`).
- **Standalone Flutter Scaffold (`mobile/`):** Initial `pai_mobile` scaffold from Version 1.
- **Synthetic Company (`synthetic_data/`):** Nova Commerce emails, suppliers, invoices, orders, restricted/injected documents, security logs, and competitors.

## Storage & Deployment Notes
- All dependencies (`.venv`, `node_modules`), model blobs (`F:\.data\ollama`), pub cache (`F:\.caches\pub`), and toolchains (`F:\.toolchains\`) are stored strictly on `F:` drive to preserve `C:` drive capacity.
- Desktop native `.exe`/`.msi` bundling requires Visual Studio C++ Build Tools (`link.exe`) in addition to the installed Rust toolchain.
- Mobile APK compilation requires Android SDK `cmdline-tools` and accepted licenses (`flutter doctor --android-licenses`), whereas Chrome/Web (`flutter run -d chrome`) works directly.
- **Live Serverpod Cloud Deployment (`pai-assistant`):** Web app at `https://pai-assistant.serverpod.space/` and API at `https://pai-assistant.api.serverpod.space/` (Starter plan trial active in Europe region).
