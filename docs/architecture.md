# PAI ASSISTANT — System Architecture

> **"Your Private AI. Your Business. Your Control."**  
> **"Think. Protect. Execute. Verify. Evolve."**

## Four Foundational Components

```
+-------------------------------------------------------------------------+
|                    COMPONENT A: PAI DESKTOP (Windows)                   |
|  React 19 + Vite + Tailwind + Recharts  <--->  Tauri 2 Rust Bridge      |
|  (16 Functional Views)                         (Scoped FS / Audit Log)  |
+------------------------------------+------------------------------------+
                                     | Authenticated Loopback API (127.0.0.1:8742)
+------------------------------------v------------------------------------+
|            LOCAL BACKEND, ORCHESTRATOR & GOVERNANCE KERNEL              |
|  FastAPI + SQLAlchemy + Alembic + SQLite (WAL)                          |
|  +---------------------------+   +-----------------------------------+  |
|  | Central Orchestrator +    |   | Deterministic Policy Engine &     |  |
|  | 7 Specialist AI Agents    |-->| Controlled Action Gateway (L0-L3) |  |
|  +---------------------------+   +-----------------+-----------------+  |
|                                                    |                    |
|  +---------------------------+   +-----------------v-----------------+  |
|  | COMPONENT C: LOCAL AI     |   | COMPONENT D: EFFECTPROOF ENGINE   |  |
|  | Ollama (127.0.0.1:11434)  |   | Before/After Read Verification +  |  |
|  | llama.cpp Adapter         |   | SHA-256 Chain + Ed25519 Signature |  |
|  +---------------------------+   +-----------------------------------+  |
+------------------------------------+------------------------------------+
                                     | Scoped QR Sync Gateway (LAN / VPN)
+------------------------------------v------------------------------------+
|                 COMPONENT B: PAI MOBILE (Flutter)                       |
|  Dashboard • AI Chat • Alerts • Approvals • EffectProof • Kill Switch   |
+-------------------------------------------------------------------------+
```

## Module Boundaries
- `desktop/`: Standalone desktop shell (`src-tauri/`) + enterprise dark-first React interface (`src/`).
- `backend/app/core/`: Loopback configuration, HMAC session auth, Fernet credential vault, prompt-injection scanner, path-scope sandbox.
- `backend/app/database/` & `backend/app/models/`: UUID-keyed SQLite/PostgreSQL-ready schema across Identity, Conversation, AI Runtime, Business Ops, Operations/Approvals, EffectProof, Cyber Defense, Market Intelligence, Memory/Learning, and Paired Devices.
- `backend/app/effectproof/`: Isolated Ed25519 key manager, independent fresh-session DB state verifier, and tamper-detecting SHA-256 hash chain.
- `backend/app/permissions/`: Deterministic 4-level autonomy policy engine and replay-protected approval execution gateway.
- `backend/app/local_ai/`: Hardware-aware, benchmark-driven task model router with enforced `OLLAMA_NO_CLOUD=1` offline guard.
- `backend/app/agents/`: Central Orchestrator + Executive, Personal, Workspace, Cyber Defense, Market Intelligence, Autonomous Operations, and Self-Improvement agents.
- `mobile/`: Lightweight Flutter companion consuming scoped Device Sync Gateway APIs.
