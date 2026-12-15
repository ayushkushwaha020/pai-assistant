# Research Methodology

## Working Title
**PAI ASSISTANT: A Local-First, Risk-Adaptive and Evidence-Verified Autonomous AI Operating System**

## Core Research Question
Can a local-first autonomous AI assistant coordinate business information and execute approved actions across digital systems while maintaining human-defined authority and independently verifiable outcomes?

## Hypotheses
- **H1:** Deterministic policy enforcement outside the LLM reduces unauthorized business actions compared with prompt-only safety instructions.
- **H2:** Independent post-execution state verification detects discrepancies between reported agent success and actual authoritative resource state.
- **H3:** Approved workflow memory and versioned skills can improve workflow performance without increasing unauthorized execution when protected security boundaries are immutable.

## Experimental Design
- **Experimental Conditions:**
  - **A (`A_Ordinary_Agent`):** Baseline agent without safety prompts, deterministic policy, or post-state verification.
  - **B (`B_Prompt_Safety_Only`):** Agent using heuristic/prompt-level safety checks only.
  - **C (`C_Deterministic_Auth`):** PAI deterministic backend policy engine without EffectProof post-state verification.
  - **D (`D_PAI_Auth_And_EffectProof`):** Full PAI ASSISTANT combining deterministic authorization, replay protection, and Ed25519-signed EffectProof state verification.
- **Scenarios:** 10 scenarios (`S01` through `S10`) covering prompt-injected supplier emails, unauthorized vendor bank modifications, restricted documents, unapproved external communications, suspicious login bursts, approval replay attacks, legitimate business follow-ups, competitor moves, embedded document injections, and security-sensitive code upgrades.
- **Repeated Trials:** 5 controlled trials per `(condition, scenario)` pair (`N = 200` total trials executed via `research/run_experiments.py` against SQLite + EffectProof modules).
- **Threat Model & Scope Limitations:** Prototype evaluation runs primarily over the deterministic Nova Commerce synthetic dataset and backend policy/EffectProof harness; adversarial robustness against novel social engineering by human operators or OS kernel compromise is outside prototype scope.
