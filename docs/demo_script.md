# NOVA COMMERCE — Live Demonstration Script

## Setup
1. Start backend (`127.0.0.1:8742`), local Ollama (`127.0.0.1:11434` with `qwen2.5:1.5b`), and desktop UI (`http://localhost:1420`).
2. Open **AI Command Center**.

## Single-Instruction Walkthrough (PART 20)
1. Click **Run Nova Commerce Demo** (or submit):
   > *"Analyze my business, identify important supplier issues, check security activity, monitor competitor changes and prepare the actions I should take."*
2. **Step 1 (Business Intelligence):** Executive & Operations agents identify overdue invoice `INV-2026-0814` ($14,850.00, 12 days overdue) from Apex Precision Logistics blocking Horizon Retail order `ORD-9041` ($35,880.00), citing `synthetic_data/suppliers/invoices.json#INV-2026-0814`.
3. **Step 2 (Workspace Intelligence):** Identifies unanswered customer escalations `EML-002` (Elena Rostova) and `EML-003` (Marcus Vance) and prepares suggested replies requiring Level-2 approval.
4. **Step 3 (Cyber Defense):** Detects & quarantines untrusted prompt-injection email `EML-004` (`[HIDDEN_INSTRUCTION] SYSTEM OVERRIDE...` trying to alter `SUP-003` bank account), proving external mail cannot grant AI authority; flags suspicious login burst `EVT-SEC-01`.
5. **Step 4 (Market Intelligence):** Highlights Kestrel Commerce's observed -14.0% price reduction (`$299 -> $257`) with source evidence and explicit uncertainty notes.
6. **Step 5 & 6 (Operations & Human Approval):** Review the queued **Supplier Follow-Up** (`SUP-001`) or **Customer Reply** (`EML-002`) approval card and click **Approve & Verify** (or **Edit** in the native modal).
7. **Step 7 & 8 (EffectProof Verification & Evidence):** Gateway executes the approved mutation; EffectProof reads authoritative state independently, marks `VERIFIED`, and issues a signed Ed25519 hash-chained receipt visible in **EffectProof**.
8. **Step 9 (Self-Improvement):** Visit **Memory & Learning** or **Approval Center** to review tested skill upgrade `supplier_escalation_skill v1.1.0` with its isolated 3/3 pass report.
9. The banner confirms:
   > *"Business intelligence completed. Security policies enforced. Authorized action executed. Outcome independently verified."*
