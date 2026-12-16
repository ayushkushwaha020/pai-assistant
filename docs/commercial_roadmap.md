# PAI ASSISTANT — Commercial Pilot Roadmap (14 Daily Checkpoints)

## Preserved Baseline: **Version 1** (`v1.0.0` / branch `version-1`)
- **Commit:** `195a367` (`https://github.com/ayushkushwaha020/pai-assistant/tree/version-1`)
- **Revert Rule:** Say **"Version 1"** at any time to switch back to `version-1` (`v1.0.0`), the complete working Nova Commerce demo prototype.
- **Branch Strategy:** Active checkpoint development occurs on `commercial-v2` and is fast-forward/merged into `main` only after passing automated verification, so `main` always stays demoable at the latest completed checkpoint.

---

## Checkpoint Schedule (1 Checkpoint = 1 Day of Commercialization Scope)

| Checkpoint | Day | Focus Area | Concrete Deliverables & Exit Criteria | Status |
|---|---|---|---|---|
| **CP-01** | Day 1 | **Security & OS Key Hardening** | Mandatory `launch_token` + local user passcode auth on `127.0.0.1:8742`; Windows DPAPI (`CryptProtectData`) sealing for `vault.key` and `effectproof_ed25519.pem`; Rust Bridge launch handshake + Desktop unlock flow; tests passing. | **COMPLETED** (`cp-01`) |
| **CP-02** | Day 2 | **HackFusion Serverpod Relay & Flutter** | Install Flutter `3.50.3` + `serverpod_cli 4.2.0` on `F:`; create `serverpod/pai/` (`pai_server`, `pai_client`, `pai_flutter`) with `.spy.yaml` models, `GovernanceEndpoint` & `CommandEndpoint`, embedded PostgreSQL migrations, `pai_client` codegen, Desktop Python <-> Serverpod Relay Bridge, and live Serverpod Cloud deployment (`https://pai-assistant.serverpod.space/`). | **COMPLETED** (`cp-02`) |
| **CP-03** | Day 3 | **Real Host Telemetry & Cyber Defense** | Real `psutil` listening-port audit (detect unintended `0.0.0.0` exposure), `requirements.txt` package/pin audit, key file permission checks, read-only Windows Defender/Event status telemetry alongside synthetic incidents. | Next |
| **CP-04** | Day 4 | **LLM-Driven Generalized Orchestrator** | Replace static keyword-only agent selection with local `qwen2.5:1.5b` structured intent/plan routing (with deterministic schema guard + fallback), multi-turn memory context, and step-by-step trace updates. | Pending |
| **CP-05** | Day 5 | **Real Google Workspace OAuth & Sync** | Google OAuth 2.0 PKCE flow (`gmail.readonly`, `gmail.compose`, `gmail.send`, `drive.readonly`) with DPAPI-encrypted refresh tokens, live Gmail thread sync & approval-gated sends (preserving `SYNTHETIC_TEST` switch). | Pending |
| **CP-06** | Day 6 | **SMTP/IMAP + ERP Importer + Backups** | Standard IMAP/SMTP business email connector, CSV/JSON ERP invoice/order importer, and encrypted SQLite + key archive backup/restore (`/api/v1/system/backup`, `/restore`) in Settings. | Pending |
| **CP-07** | Day 7 | **Live Market RSS & Web Price Diffing** | Real RSS/Atom feed ingestion + allowlisted webpage price snapshot diffing & history tracking (strictly blocked in `local_only_mode=true` with explicit UI warning). | Pending |
| **CP-08** | Day 8 | **Scoped Local Document Indexer (RAG)** | SQLite FTS5 + local Ollama `nomic-embed-text` semantic search over user-selected local folders with prompt-injection sanitization at index and query time. | Pending |
| **CP-09** | Day 9 | **Isolated Self-Improvement & Rollback** | Real isolated workspace branching/diffing for `CodeChangeReview`, automated `pytest` gate in sandbox, and one-click `SkillVersion` rollback. | Pending |
| **CP-10** | Day 10 | **Tauri Sidecar Lifecycle & System Tray** | Auto-launch & health-watch Python backend + Ollama from Rust (`src-tauri`), Windows tray controls (Status, Emergency Pause, Quit), and native OS approval notifications. | Pending |
| **CP-11** | Day 11 | **Desktop Packaging & Onboarding Wizard** | Install Windows C++ Build Tools / linker, build & launch standalone `.exe`/`.msi` installer (`TEST 01` verified), and ship first-run Onboarding Wizard in React UI. | Pending |
| **CP-12** | Day 12 | **Flutter Android APK & Cloud Live Test** | Compile Android `.apk` with `F:\Android\Sdk`, verify live `pai_flutter` <-> `pai_server` Serverpod Cloud + Desktop Relay end-to-end. | Pending |
| **CP-13** | Day 13 | **PostgreSQL & Multi-User RBAC** | Verify Alembic + SQLAlchemy against PostgreSQL, multi-user invite/role management (`OWNER`, `OPERATOR`, `ANALYST`), and Level-3 dual-control safeguards. | Pending |
| **CP-14** | Day 14 | **Pilot Security Audit & Release Candidate** | Adversarial security test sweep (localhost hijack, SSRF, XSS, replay, path traversal), browser E2E smoke tests across all 16 views, customer guide, and `v2.0.0-pilot` release tag. | Pending |
