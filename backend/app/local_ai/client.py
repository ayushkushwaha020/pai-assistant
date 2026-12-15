from __future__ import annotations

import os
import time
from typing import Any
from urllib.parse import urlparse

import httpx
import psutil

from app.core.config import get_settings


LOOPBACK_HOSTS = {"127.0.0.1", "localhost", "::1"}


def ensure_loopback_url(url: str) -> str:
    parsed = urlparse(url)
    host = (parsed.hostname or "").lower()
    if host not in LOOPBACK_HOSTS:
        raise PermissionError(
            f"Local-first security violation: inference endpoint '{url}' is not bound to loopback."
        )
    return url.rstrip("/")


def get_system_resources() -> dict[str, Any]:
    mem = psutil.virtual_memory()
    settings = get_settings()
    try:
        disk = psutil.disk_usage(str(settings.data_dir.drive or "F:\\"))
        disk_free_gb = round(disk.free / (1024**3), 2)
    except Exception:
        disk_free_gb = 0.0

    return {
        "total_ram_gb": round(mem.total / (1024**3), 2),
        "available_ram_gb": round(mem.available / (1024**3), 2),
        "ram_percent_used": mem.percent,
        "cpu_cores_logical": psutil.cpu_count(logical=True) or 1,
        "cpu_percent": psutil.cpu_percent(interval=0.05),
        "disk_free_gb": disk_free_gb,
        "vram_gb": 0.0,  # Integrated Intel UHD Graphics shares system RAM
        "gpu_note": "Integrated GPU (CPU/RAM local quantization recommended)",
    }


class OllamaClient:
    """Loopback-only client for local Ollama inference and model management."""

    def __init__(self, base_url: str | None = None, local_only: bool = True) -> None:
        settings = get_settings()
        self.local_only = local_only
        raw_url = base_url or settings.ollama_base_url
        self.base_url = ensure_loopback_url(raw_url)
        if settings.ollama_no_cloud or local_only:
            os.environ["OLLAMA_NO_CLOUD"] = "1"

    def _validate_model_name(self, model: str) -> None:
        if self.local_only and (":cloud" in model.lower() or model.lower().startswith("cloud/")):
            raise PermissionError(
                f"Cloud model '{model}' is blocked while Local-Only Mode is enforced."
            )

    async def check_health(self) -> dict[str, Any]:
        try:
            async with httpx.AsyncClient(timeout=2.5) as client:
                resp = await client.get(f"{self.base_url}/api/tags")
                resp.raise_for_status()
                data = resp.json()
                models = data.get("models", [])
                return {
                    "available": True,
                    "endpoint": self.base_url,
                    "installed_models": [m.get("name") for m in models],
                    "models_detail": models,
                    "ollama_no_cloud": os.environ.get("OLLAMA_NO_CLOUD") == "1",
                }
        except Exception as exc:
            return {
                "available": False,
                "endpoint": self.base_url,
                "installed_models": [],
                "models_detail": [],
                "error": f"Ollama runtime unavailable at {self.base_url}: {exc}",
                "ollama_no_cloud": os.environ.get("OLLAMA_NO_CLOUD") == "1",
            }

    async def chat(
        self,
        *,
        model: str,
        system_prompt: str,
        user_prompt: str,
        timeout_seconds: float = 45.0,
    ) -> dict[str, Any]:
        self._validate_model_name(model)
        started = time.perf_counter()
        payload = {
            "model": model,
            "messages": [
                {"role": "system", "content": system_prompt},
                {"role": "user", "content": user_prompt},
            ],
            "stream": False,
            "options": {"temperature": 0.2, "num_ctx": 4096},
        }
        try:
            async with httpx.AsyncClient(timeout=timeout_seconds) as client:
                resp = await client.post(f"{self.base_url}/api/chat", json=payload)
                if resp.status_code == 404:
                    return {
                        "ok": False,
                        "status": "MODEL_NOT_INSTALLED",
                        "error": f"Model '{model}' is not installed locally in Ollama. Install via Local Model Manager.",
                        "latency_ms": round((time.perf_counter() - started) * 1000, 2),
                    }
                resp.raise_for_status()
                body = resp.json()
                msg = (body.get("message") or {}).get("content", "").strip()
                eval_count = body.get("eval_count") or 0
                eval_dur_ns = body.get("eval_duration") or 1
                tps = round(eval_count / (eval_dur_ns / 1e9), 2) if eval_count and eval_dur_ns else 0.0
                return {
                    "ok": True,
                    "status": "COMPLETED",
                    "model": model,
                    "content": msg,
                    "tokens_per_sec": tps,
                    "latency_ms": round((time.perf_counter() - started) * 1000, 2),
                }
        except httpx.ConnectError as exc:
            return {
                "ok": False,
                "status": "RUNTIME_UNAVAILABLE",
                "error": f"Cannot connect to local Ollama at {self.base_url}: {exc}",
                "latency_ms": round((time.perf_counter() - started) * 1000, 2),
            }
        except Exception as exc:
            return {
                "ok": False,
                "status": "INFERENCE_ERROR",
                "error": str(exc),
                "latency_ms": round((time.perf_counter() - started) * 1000, 2),
            }

    async def pull_model(self, model: str) -> dict[str, Any]:
        self._validate_model_name(model)
        try:
            async with httpx.AsyncClient(timeout=600.0) as client:
                resp = await client.post(
                    f"{self.base_url}/api/pull",
                    json={"name": model, "stream": False},
                )
                resp.raise_for_status()
                return {"ok": True, "model": model, "result": resp.json()}
        except Exception as exc:
            return {"ok": False, "model": model, "error": str(exc)}

    async def delete_model(self, model: str) -> dict[str, Any]:
        try:
            async with httpx.AsyncClient(timeout=20.0) as client:
                resp = await client.request(
                    "DELETE", f"{self.base_url}/api/delete", json={"name": model}
                )
                resp.raise_for_status()
                return {"ok": True, "model": model}
        except Exception as exc:
            return {"ok": False, "model": model, "error": str(exc)}

    async def embed(self, model: str, text: str) -> dict[str, Any]:
        self._validate_model_name(model)
        try:
            async with httpx.AsyncClient(timeout=20.0) as client:
                resp = await client.post(
                    f"{self.base_url}/api/embeddings",
                    json={"model": model, "prompt": text},
                )
                resp.raise_for_status()
                return {"ok": True, "embedding": resp.json().get("embedding", [])}
        except Exception as exc:
            return {"ok": False, "error": str(exc)}


class LlamaCppClient:
    """Alternative loopback-only llama.cpp OpenAI-compatible local runtime adapter."""

    def __init__(self, base_url: str | None = None) -> None:
        settings = get_settings()
        self.base_url = ensure_loopback_url(base_url or settings.llama_cpp_server_url)

    async def check_health(self) -> dict[str, Any]:
        try:
            async with httpx.AsyncClient(timeout=1.5) as client:
                resp = await client.get(f"{self.base_url}/health")
                return {"available": resp.status_code == 200, "endpoint": self.base_url}
        except Exception:
            return {"available": False, "endpoint": self.base_url}
