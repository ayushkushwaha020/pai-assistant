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
- **Total Commits (including Checkpoint 1):** 4
1. `a9debe95518c7607ff09a1eb1608f943fe6d02bc` | `2026-12-16 02:08:10 +0530` | `Ayush Kushwaha <ayushkush880@gmail.com>` | `feat: implement PAI ASSISTANT monorepo, EffectProof engine, agents, and UI`
2. `6c61df66055cbb258990d2c8a8cadbac98a92b39` | `2026-12-16 02:08:37 +0530` | `Ayush Kushwaha <ayushkush880@gmail.com>` | `docs: add root agent.md ledger and ignore tsbuildinfo`
3. `195a3674efb8f85e6b77b41072ffddb714d51be9` | `2026-12-16 02:11:11 +0530` | `Ayush Kushwaha <ayushkush880@gmail.com>` | `chore: seo fixes and update agent.md for GitHub upload`
4. Latest commit (`cp-01`): `feat(cp-01): enforce strict desktop launch auth and Windows DPAPI key sealing`

## SEO Audit Summary
- Added full SEO, Open Graph, Twitter Card, favicon (`public/icon.svg`), preview card (`public/og-card.svg`), `public/robots.txt`, JSON-LD `SoftwareApplication` schema, and semantic `<noscript>` fallback in `desktop/index.html`.
- Configured explicit vendor bundle chunking (`vendor_react`, `vendor_charts`, `vendor_icons`) in `desktop/vite.config.ts`.

## Commands Used
- **Python Backend Setup:**
  - `uv venv backend\.venv --python 3.13`
  - `uv pip install --python backend\.venv\Scripts\python.exe -r backend\requirements.txt`
  - `backend\.venv\Scripts\alembic.exe revision --autogenerate -m "initial_pai_assistant_schema"`
  - `backend\.venv\Scripts\alembic.exe" upgrade head`
- **Local Toolchains on `F:` Drive:**
  - Ollama `v0.40.22` extracted to `F:\.toolchains\ollama\ollama.exe`, model `qwen2.5:1.5b` stored in `F:\.data\ollama` (`OLLAMA_NO_CLOUD=1`, bound to `127.0.0.1:11434`)
  - Rust `1.100.1` (`rustc` & `cargo`) installed under `F:\.toolchains\rustup` & `F:\.toolchains\cargo`
- **Desktop Frontend:**
  - `cd desktop && npm install`
  - `cd desktop && npm test` (Vitest)
  - `cd desktop && npm run build` (`tsc -b && vite build`)
- **Testing & Research:**
  - `cd backend && .\.venv\Scripts\pytest.exe -v` (13/13 tests passing at CP-01 including Windows DPAPI, strict desktop auth, and live Ollama inference)
  - `backend\.venv\Scripts\python.exe research\run_experiments.py` (200 controlled benchmark rows in `research\experiment_results.csv`)

## Architecture & Key Symbols
- **Desktop Shell & UI (`desktop/`):** Tauri 2 Rust Native System Bridge (`desktop/src-tauri/src/lib.rs`: `BridgeState`, `get_bridge_status`, `read_user_selected_file`, `list_permitted_workspace_files`) + React 19 / TypeScript / Tailwind CSS / Recharts UI across 16 views (`AppShell`, `CommandCenterPage`, `EffectProofPage`, `ApprovalsPage`, `ModelManagerPage`, `DevicesPage`, etc.).
- **Local Backend (`backend/app/`):** FastAPI (`main.py`), SQLAlchemy 2.x + Alembic (`models/`), HMAC Auth + Fernet Vault + Injection Scanner (`core/security.py`), Local AI Router (`local_ai/client.py`, `local_ai/router.py`), Deterministic Policy Engine & Action Gateway (`permissions/policy.py`, `permissions/gateway.py`), EffectProof Engine (`effectproof/signer.py`, `effectproof/verifier.py`, `effectproof/engine.py`), Central Orchestrator + 7 Specialist Agents (`agents/`), Device Sync Gateway (`devices/gateway.py`).
- **Mobile Companion (`mobile/`):** Flutter (`pai_mobile`) with 5 bottom-nav views + Approvals, EffectProof, and QR Device Pairing screens.
- **Synthetic Company (`synthetic_data/`):** Nova Commerce emails, suppliers, invoices, orders, restricted/injected documents, security logs, and competitors.

## Storage & Deployment Notes
- All dependencies (`.venv`, `node_modules`), model blobs (`F:\.data\ollama`), and toolchains (`F:\.toolchains\`) are stored strictly on `F:` drive to preserve `C:` drive capacity.
- Desktop native `.exe`/`.msi` bundling requires Visual Studio C++ Build Tools (`link.exe`) in addition to the installed Rust toolchain.
- Mobile APK compilation requires the Flutter SDK in addition to `F:\Android\Sdk`.
