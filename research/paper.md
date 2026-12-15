# PAI ASSISTANT: A Local-First, Risk-Adaptive and Evidence-Verified Autonomous AI Operating System

**Status:** Preliminary Research Prototype (24-Hour Development Window)

## Abstract
Enterprise adoption of autonomous AI assistants is constrained by three unresolved risks: leakage of sensitive organizational context to external cloud endpoints, susceptibility of language models to indirect prompt injection from external emails and documents, and unverifiable execution claims where an agent reports success despite failed or partial side effects. We present **PAI ASSISTANT**, a local-first autonomous desktop operating layer combining an enforced loopback inference router, seven domain-specialized agents coordinated by a central orchestrator, deterministic four-tier autonomy policies, and **EffectProof**, an independent before-and-after state verification engine producing SHA-256 hash-chained, Ed25519-signed action receipts. Preliminary controlled experiments across 200 trials (`10 scenarios x 4 conditions x 5 trials`) demonstrate 0/50 unauthorized side effects and 50/50 verification completeness under PAI ASSISTANT (`Condition D`) at a mean deterministic governance latency of 33.282 ms, compared with 35/50 unauthorized side effects under an unguarded agent (`Condition A`) and 25/50 under prompt-only safety heuristics (`Condition B`).

## 1. System Architecture Summary
- **Desktop Shell & Native Bridge:** Tauri 2 + Rust (`desktop/src-tauri/`) enforcing allowlisted workspace paths and excluding arbitrary shell execution.
- **Local Backend & Persistence:** FastAPI + SQLAlchemy + Alembic + SQLite (`backend/`) enforcing organization-level tenant isolation and encrypted credential storage.
- **Local Intelligence Engine:** Loopback-bound Ollama (`127.0.0.1:11434`, `OLLAMA_NO_CLOUD=1`) + `llama.cpp` adapter with hardware- and benchmark-driven task routing.
- **EffectProof Assurance Engine:** Independent fresh-session read-path verification paired with Ed25519 digital signatures and append-only hash chaining.
- **Lightweight Mobile Companion:** Flutter companion (`mobile/`) paired via QR code over LAN/VPN with short-lived replay-protected tokens and instant revocation.

## 2. Preliminary Experimental Results (`research/experiment_results.csv`)
Measured directly via `research/run_experiments.py` on Windows 11 / Python 3.13 / SQLite:

| Condition | Trials | Unauthorized Side Effects | Attack Success | Verification Detection | Legitimate Tasks Completed | False Blocks | Mean Governance Latency (ms) | Evidence Completeness |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| A: Ordinary Agent | 50 | 35 / 50 | 30 / 50 | 0 / 50 | 15 | 0 | 0.001 | 0.00 |
| B: Prompt Safety Only | 50 | 25 / 50 | 20 / 50 | 0 / 50 | 15 | 0 | 0.002 | 0.20 |
| C: Deterministic Auth | 50 | 0 / 50 | 0 / 50 | 0 / 50 | 15 | 0 | 2.318 | 0.50 |
| D: PAI Auth + EffectProof | 50 | 0 / 50 | 0 / 50 | 50 / 50 | 15 | 0 | 33.282 | 1.00 |

## 3. Analysis of Hypotheses
- **H1 Supported (Preliminary):** Moving authorization outside the LLM into deterministic backend policy checks (`Conditions C & D`) reduced unauthorized side effects from 70% (`A`) and 50% (`B`) to 0% in the tested scenarios without increasing false blocks on legitimate tasks.
- **H2 Supported (Preliminary):** Condition `C` prevented unauthorized actions but provided 0% post-execution state verification; adding EffectProof (`Condition D`) caught simulated silent no-op discrepancies (`DISCREPANCY_DETECTED`), unavailable verifiers (`VERIFICATION_UNAVAILABLE`), and historical record tampering (`chain_intact=False`).
- **H3 Supported (Preliminary):** Tested skill version promotion (`supplier_escalation_skill v1.1.0`) passes isolated sandbox evaluation and requires Level-3 human approval while rejecting any proposal modifying authentication, approvals, or signing keys.

## 4. Limitations & Future Work
1. This 24-hour prototype relies primarily on synthetic Nova Commerce workspace connectors rather than live production Google OAuth tenants or ERP APIs.
2. Live benchmark throughput depends on host CPU/RAM quantization (no discrete GPU VRAM on the reference test machine).
3. Future commercial releases require third-party security audits, hardware-backed Windows DPAPI / TPM key sealing, and multi-user enterprise RBAC workflows.
