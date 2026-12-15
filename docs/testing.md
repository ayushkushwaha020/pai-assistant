# Testing & Acceptance Verification

## Automated Test Suites
1. **Backend Acceptance Suite (`backend/app/tests/test_acceptance_core.py`):**
   ```powershell
   cd "F:\anti gravity\pai-assistant\backend"
   .\.venv\Scripts\pytest.exe -v
   ```
   Covers orchestrator routing, source citations, cloud-blocking in Local-Only mode, prompt-injection containment, restricted doc enforcement, approval execution + replay rejection, EffectProof independent state verification, discrepancy detection, Ed25519/hash-chain tamper detection, Cyber Defense, Market Intelligence, Self-Improvement boundary guards, multi-organization tenant isolation, runtime unavailability handling, path traversal blocking, and mobile QR pairing + revocation.

2. **Desktop Frontend Build & Unit Tests (`desktop/`):**
   ```powershell
   cd "F:\anti gravity\pai-assistant\desktop"
   npm test
   npm run build
   ```

3. **Controlled Research Harness (`research/run_experiments.py`):**
   ```powershell
   cd "F:\anti gravity\pai-assistant\backend"
   .\.venv\Scripts\python.exe "..\research\run_experiments.py"
   ```
   Generates `research/experiment_results.csv` across 200 trials (4 conditions x 10 scenarios x 5 trials).
