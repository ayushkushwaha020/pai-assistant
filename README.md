# PAI ASSISTANT

**"Your Private AI. Your Business. Your Control."**  
**"Think. Protect. Execute. Verify. Evolve."**

PAI ASSISTANT is a local-first autonomous AI operating system designed for individuals and businesses. It coordinates seven domain-specialized AI agents via a central orchestrator, routes inference strictly through local open-weight models (Ollama / `llama.cpp`), enforces deterministic human-approved autonomy policies outside the LLM, and verifies real post-execution outcomes through the **EffectProof Assurance Engine** (before/after authoritative read verification, SHA-256 hash chaining, and Ed25519 cryptographic signatures).

## Project Structure
- `desktop/` — Tauri 2 Rust Native System Bridge (`src-tauri/`) + React 19 / TypeScript / Tailwind / Recharts desktop UI (16 views).
- `backend/` — Python FastAPI + Pydantic + SQLAlchemy + Alembic + SQLite backend, local AI model router, deterministic policy gateway, EffectProof engine, and 24-test acceptance harness.
- `mobile/` — Lightweight Flutter companion (`PAI MOBILE`) for business summaries, AI chat, alerts, emergency pause, and QR-paired approvals.
- `shared/` — Cross-platform design tokens, JSON schemas, and API contracts.
- `synthetic_data/` — **Nova Commerce** synthetic enterprise dataset (emails, suppliers, overdue invoices, delayed orders, restricted docs, security telemetry, competitor price drops).
- `research/` — Controlled experimental evaluation (`run_experiments.py`, `experiment_results.csv`, `literature_review.md`, `research_methodology.md`, `paper.md`).
- `docs/` — Architecture, API reference, installation, security, privacy, testing, and Nova Commerce demo walkthrough.
- `scripts/` — Windows startup (`start_pai.ps1`) and DB initialization (`init_db.ps1`) utilities.

## Quick Start
1. Initialize SQLite schema & Nova Commerce seed: `.\scripts\init_db.ps1`
2. Start Ollama, FastAPI (`127.0.0.1:8742`), and Desktop UI (`http://127.0.0.1:1420`): `.\scripts\start_pai.ps1`
3. Run tests:
   - Backend: `cd backend && .\.venv\Scripts\pytest.exe -v`
   - Frontend: `cd desktop && npm test && npm run build`
   - Research benchmark: `cd backend && .\.venv\Scripts\python.exe ..\research\run_experiments.py`
