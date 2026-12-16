$ErrorActionPreference = "Stop"

# Enforce F: drive storage & local-only Ollama environment
$env:OLLAMA_MODELS = "F:\.data\ollama"
$env:OLLAMA_HOST = "127.0.0.1:11434"
$env:OLLAMA_NO_CLOUD = "1"
$env:RUSTUP_HOME = "F:\.toolchains\rustup"
$env:CARGO_HOME = "F:\.toolchains\cargo"

if (Test-Path "F:\.toolchains\ollama\ollama.exe") {
    $ollamaRunning = $false
    try {
        Invoke-RestMethod -Uri "http://127.0.0.1:11434/api/tags" -TimeoutSec 2 | Out-Null
        $ollamaRunning = $true
    } catch {
        $ollamaRunning = $false
    }
    if (-not $ollamaRunning) {
        Write-Host "Starting local Ollama on 127.0.0.1:11434..."
        Start-Process -FilePath "F:\.toolchains\ollama\ollama.exe" -ArgumentList "serve" -WindowStyle Hidden
        Start-Sleep -Seconds 2
    }
}

Write-Host "Unsealing DPAPI Desktop Launch Token..."
$launchToken = & "F:\anti gravity\pai-assistant\backend\.venv\Scripts\python.exe" -c "import sys; sys.path.insert(0, r'F:\anti gravity\pai-assistant\backend'); from app.core.security import CredentialVault; print(CredentialVault().get_or_create_desktop_launch_token())"
$env:VITE_PAI_LAUNCH_TOKEN = $launchToken.Trim()

Write-Host "Starting PAI ASSISTANT Backend (127.0.0.1:8742)..."
$backendProc = Start-Process -FilePath "F:\anti gravity\pai-assistant\backend\.venv\Scripts\uvicorn.exe" `
    -ArgumentList "app.main:app", "--host", "127.0.0.1", "--port", "8742" `
    -WorkingDirectory "F:\anti gravity\pai-assistant\backend" -PassThru

Write-Host "Starting PAI ASSISTANT Desktop UI (http://127.0.0.1:1420)..."
Set-Location "F:\anti gravity\pai-assistant\desktop"
npm run dev
