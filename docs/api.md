# PAI ASSISTANT — Local & Gateway REST API Reference (`/api/v1`)

All endpoints except `/api/v1/health`, `/api/v1/auth/desktop-session`, `/api/v1/devices/pair`, and `/api/v1/devices/refresh` require an `Authorization: Bearer <token>` header bound to `user_id`, `organization_id`, `role`, and (for mobile) an active `device_id`.

## Core & Authentication
- `GET /api/v1/health` — Backend status, operating mode, `local_only_mode`, `emergency_paused`, live Ollama availability.
- `POST /api/v1/auth/desktop-session` — Validates organization membership and launch secret; issues signed desktop bearer token.
- `GET /api/v1/auth/me` — Returns current authenticated claims.

## Intelligence & Specialist Agents
- `POST /api/v1/chat` — Central Orchestrator endpoint (`instruction`, `workspace_scope`, `use_local_llm`).
- `GET /api/v1/conversations` & `GET /api/v1/conversations/{id}` — Persisted conversations and source citations.
- `GET /api/v1/agents`, `POST /api/v1/agents/{agent_id}/run`, `GET /api/v1/agent-runs` — Agent registry and direct execution.

## Local AI Model Manager
- `GET /api/v1/models` — System RAM/CPU/disk resources, live Ollama & llama.cpp status, model catalog, benchmarks, task routing recommendation.
- `POST /api/v1/models/download` — Desktop-only model pull (blocks `:cloud` tags in enforced Local-Only Mode).
- `DELETE /api/v1/models/{model_name}` — Desktop-only model removal.
- `POST /api/v1/models/benchmark` — Runs live local benchmark and stores measured throughput/latency.
- `POST /api/v1/models/default` — Sets default model.

## Workspace, Operations, Security & Market
- `GET /api/v1/workspace/overview` — Synthetic Gmail, Drive, integrations & scopes (hides `RESTRICTED` docs unless explicitly cleared).
- `GET /api/v1/workspace/personal`, `POST /api/v1/workspace/personal/notes`, `POST /api/v1/workspace/personal/reminders` — Strictly isolated personal data.
- `GET /api/v1/workspace/scoped-file?relative_path=...` — Desktop-only path-sandboxed file reader.
- `GET /api/v1/operations/overview`, `POST /api/v1/operations/propose` — Suppliers, invoices, orders, tasks, workflows, and action proposals.
- `GET /api/v1/security/events`, `POST /api/v1/security/analyze-logs` — Cyber Defense telemetry, local hygiene checks, vulnerability findings.
- `GET /api/v1/market/alerts`, `POST /api/v1/market/scan`, `POST /api/v1/market/rss-preview` — Competitor profiles, observations with uncertainty, alerts.

## Approvals, EffectProof, Memory & Governance
- `GET /api/v1/approvals`, `POST /api/v1/approvals/{id}/approve`, `POST /api/v1/approvals/{id}/reject` — Human approval center (replay & expiry protected).
- `GET /api/v1/effectproof/receipts`, `POST /api/v1/effectproof/verify/{id}`, `POST /api/v1/effectproof/verify-chain` — Cryptographic evidence ledger & tamper detection.
- `GET /api/v1/memory`, `POST /api/v1/memory`, `DELETE /api/v1/memory/{id}` — Approved business memory management.
- `GET /api/v1/improvements`, `POST /api/v1/improvements/propose` — Skill evolution proposals (rejects protected security boundary changes).
- `GET /api/v1/reports/summary`, `GET /api/v1/settings`, `PATCH /api/v1/settings`.

## Mobile Device Pairing & Sync Gateway
- `GET /api/v1/devices`, `POST /api/v1/devices/pair/init`, `POST /api/v1/devices/pair`, `POST /api/v1/devices/refresh`, `POST /api/v1/devices/revoke`, `GET /api/v1/sync/status`.
