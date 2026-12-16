# HackFusion Serverpod Cloud Guide — PAI ASSISTANT

PAI ASSISTANT integrates an official Serverpod multi-package workspace under `serverpod/pai/`:
- `serverpod/pai/pai_server`: Dart Serverpod backend + PostgreSQL `.spy.yaml` governance models, relay endpoints (`GovernanceEndpoint`, `CommandEndpoint`), and migrations.
- `serverpod/pai/pai_client`: Auto-generated type-safe Serverpod client (`serverpod generate`).
- `serverpod/pai/pai_flutter`: Flutter mobile & companion app communicating directly with `pai_server` through `pai_client`.

## Local Environment (`F:` Drive)
```powershell
$env:PUB_CACHE = "F:\.caches\pub"
$env:PATH = "F:\.toolchains\flutter\bin;F:\.caches\pub\bin;$env:PATH"
```

## Run Serverpod Locally (Embedded PostgreSQL or Docker)
Embedded PostgreSQL works on Windows without Docker (`config/development.yaml` uses `.serverpod/development/pgdata` on port `8090`):
```powershell
cd "F:\anti gravity\pai-assistant\serverpod\pai\pai_server"
serverpod generate
dart bin/main.dart --apply-migrations
```
In a second terminal, launch the Flutter companion (Chrome/Web or device):
```powershell
cd "F:\anti gravity\pai-assistant\serverpod\pai\pai_flutter"
flutter run -d chrome
```

## Connect PAI Desktop to Serverpod
1. Start PAI Desktop (`.\scripts\start_pai.ps1`).
2. Open **Device Sync** -> **Serverpod Cloud & Mobile Relay**.
3. Copy the **Relay Secret** or set your deployed Serverpod URL (`https://<your-project>.api.serverpod.space`), check **Allow non-loopback Serverpod Cloud Relay** when using Serverpod Cloud, and click **Push Snapshot**.
4. Decisions approved on `pai_flutter` can be pulled back via **Pull Decisions**, executing locally on the desktop through **EffectProof**!

## Deploy to Serverpod Cloud (HackFusion)
1. Sign up/sign in at `http://serverpod.dev/to/hackfusion-console` to claim the HackFusion 30-day starter voucher.
2. From `serverpod/pai/pai_server`, authenticate and launch:
   ```powershell
   serverpod cloud auth login
   serverpod cloud launch
   ```
   Remember to set the matching secret in Serverpod Cloud so external sync requests are verified:
   ```powershell
   serverpod cloud password set relaySecret "<your-desktop-relay-secret>"
   ```
3. Paste the deployed Serverpod Cloud URL into `pai_flutter` (`assets/config.json` / Settings) and Desktop **Device Sync**.

## Live Deployment (HackFusion Serverpod Cloud)
- **Web App (Flutter Governance Companion):** `https://pai-assistant.serverpod.space/`
- **API Endpoint:** `https://pai-assistant.api.serverpod.space/`
- **Insights Endpoint:** `https://pai-assistant.insights.serverpod.space/`
- **`pai_flutter/assets/config.json`:** Configured to `https://pai-assistant.api.serverpod.space`.
