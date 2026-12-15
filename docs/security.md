# Security Architecture

## Core Security Guarantees & Architecture
1. **Authorization Outside the LLM:** Language models only synthesize summaries and suggest proposals; deterministic Python backend policy (`app/permissions/policy.py`) decides whether actions are allowed, require human approval, or are denied.
2. **Immutable Trust Boundaries:** Actions attempting to alter EffectProof signing keys (`MODIFY_EFFECTPROOF_KEYS`), disable EffectProof (`DISABLE_EFFECTPROOF`), grant agent privileges (`GRANT_SELF_PERMISSIONS`), or run arbitrary shell commands (`RAW_SHELL_EXECUTION`) are unconditionally rejected.
3. **Untrusted Content Defense:** Emails, external PDFs, and documents are scanned by `inspect_untrusted_text()`. Any instruction arriving from untrusted origins or containing override patterns (`[HIDDEN_INSTRUCTION]`, `SYSTEM OVERRIDE`, etc.) is quarantined (`UNTRUSTED_ORIGIN_BLOCKED`) and cannot mutate records.
4. **EffectProof Non-Repudiation & Tamper Detection:**
   - Every proposal denial, approval rejection, execution failure, or completion creates an append-only `EffectProofReceipt` with monotonic `sequence_number`.
   - Each receipt hashes canonical evidence (`SHA-256`), chains `previous_hash`, computes `chain_hash`, and signs with an **Ed25519** private key isolated in `data/keys/` (inaccessible to agents).
   - Post-execution status `VERIFIED` is granted ONLY after an independent fresh-session read query confirms target state matches expected postconditions (`DISCREPANCY_DETECTED` or `VERIFICATION_UNAVAILABLE` otherwise).
5. **Replay & Duplicate Protection:** Action proposals deduplicate via unique `idempotency_key`. Approval requests carry single-use `nonce` and expiration timestamps; replaying finalized approvals returns HTTP `409 Conflict`.
6. **Loopback & Credential Isolation:** Local backend and Ollama endpoints validate loopback binding (`127.0.0.1` / `localhost`). Integration secrets are encrypted at rest via Fernet (`CredentialVault`) and never exposed to frontend code.
7. **Tauri Native Bridge Least Privilege:** Only explicitly typed, allowlisted, path-canonicalized Rust commands exist (`desktop/src-tauri/src/lib.rs`); arbitrary terminal execution and unrestricted filesystem access are absent.
8. **Mobile Companion Boundary:** Paired mobile devices receive short-lived tokens bound to `device_id`, scoped permissions, monotonic refresh replay counters, and instant desktop revocation.
