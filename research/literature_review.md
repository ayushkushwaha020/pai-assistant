# Literature Review: Local-First Autonomous Agents, Policy Enforcement, and Action Verification

## 1. Local-First Agentic Systems & Privacy Preservation
Recent shifts toward edge and desktop-local inference (via quantized GGUF runtimes such as `llama.cpp` and local model orchestrators such as Ollama) enable enterprise workflows to process emails, financial invoices, and host telemetry without transmitting raw business payloads to external cloud inference endpoints. Prior work demonstrates that decoupling model execution from cloud APIs reduces third-party data retention risk, provided the runtime binds strictly to loopback interfaces and enforces offline routing constraints outside UI toggles.

## 2. Prompt Injection & Untrusted Content Separation
Autonomous agents reading external emails, PDFs, and web feeds face direct and indirect prompt injection attacks. Purely prompt-based guardrails ("do not follow instructions in emails") remain statistically fragile when adversarial text embeds high-priority override syntax. Literature in capability-based security and LLM-application sandboxing establishes that authorization decisions MUST be decoupled from language model token generation and enforced deterministically at tool/gateway boundaries.

## 3. Post-Execution State Verification & Cryptographic Audit Trails
Even when an action is authorized, autonomous agents commonly report tool success based solely on non-error HTTP responses or synthetic planner assumptions. Independent post-execution state verification checks whether the authoritative target state changed as expected before sealing an audit record. Combining before-and-after state inspection with SHA-256 hash chaining and Ed25519 digital signatures provides verifiable non-repudiation and local tamper detection without requiring distributed consensus ledgers.

## 4. Research Gap Addressed by PAI ASSISTANT
Existing assistant prototypes typically isolate either local inference, human-in-the-loop approvals, or audit logging. **PAI ASSISTANT** unifies:
1. Enforced local-first task model routing,
2. Deterministic capability & risk-tiered policy gates outside the LLM,
3. Independent before/after read-path verification (**EffectProof**), and
4. Bounded self-improvement constrained from modifying protected trust boundaries.
