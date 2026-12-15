# Installation & Setup Guide

## Storage & Workspace Layout
All PAI ASSISTANT source code, Python `.venv`, `node_modules`, SQLite database (`data/pai_assistant.db`), Ed25519 keys (`data/keys/`), and Ollama models (`F:\.data\ollama`) reside on `F:` drive to keep `C:` drive overhead minimal.

## 1. Environment Configuration
Copy `.env.example` to `.env` if customizing ports or model names. By default:
- Backend binds strictly to `127.0.0.1:8742`
- Ollama binds strictly to `127.0.0.1:11434` with `OLLAMA_NO_CLOUD=1` and `OLLAMA_MODELS=F:\.data\ollama`

## 2. Database Initialization
```powershell
cd "F:\anti gravity\pai-assistant\backend"
.\.venv\Scripts\alembic.exe upgrade head
.\.venv\Scripts\python.exe -c "from app.database.session import SessionLocal; from app.database.seed import seed_database; db=SessionLocal(); print(seed_database(db)); db.close()"
```
Or run `.\scripts\init_db.ps1`.

## 3. Local AI Runtime Setup (Ollama)
Portable Ollama is installed at `F:\.toolchains\ollama\ollama.exe` with model storage at `F:\.data\ollama`:
```powershell
$env:OLLAMA_MODELS = "F:\.data\ollama"
$env:OLLAMA_HOST = "127.0.0.1:11434"
$env:OLLAMA_NO_CLOUD = "1"
F:\.toolchains\ollama\ollama.exe serve
F:\.toolchains\ollama\ollama.exe pull qwen2.5:1.5b
```

## 4. Starting Backend + Desktop Interface
```powershell
# Terminal 1 — Local Backend
cd "F:\anti gravity\pai-assistant\backend"
.\.venv\Scripts\uvicorn.exe app.main:app --host 127.0.0.1 --port 8742

# Terminal 2 — React Desktop Frontend
cd "F:\anti gravity\pai-assistant\desktop"
npm run dev
```
Or run `.\scripts\start_pai.ps1`.

## 5. Native Windows Desktop Binary Packaging (Tauri 2)
Rust (`rustc 1.100.1` / `cargo 1.100.1`) is installed at `F:\.toolchains\cargo\bin`. Compiling the standalone Windows `.exe`/`.msi` installer via `cargo tauri build` additionally requires Microsoft Visual Studio C++ Build Tools + Windows 10/11 SDK (`link.exe`, `kernel32.lib`) on Windows.

## 6. Mobile Companion (Flutter)
Flutter source code resides under `mobile/`. After installing the Flutter SDK, run `flutter pub get` and `flutter run` inside `mobile/` and pair using the QR challenge generated on the desktop **Device Sync** page.
