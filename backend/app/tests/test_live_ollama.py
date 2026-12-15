from __future__ import annotations

import asyncio
import pytest
from fastapi.testclient import TestClient

from app.local_ai.client import OllamaClient


def test_02_03_24_live_ollama_local_inference_and_orchestration(
    client: TestClient, desktop_headers: dict[str, str]
):
    health = asyncio.run(OllamaClient(local_only=True).check_health())
    if not health.get("available") or not health.get("installed_models"):
        pytest.skip("Live Ollama daemon or local model weights not ready yet.")

    model_name = health["installed_models"][0]
    models_resp = client.get("/api/v1/models", headers=desktop_headers)
    assert models_resp.status_code == 200
    mdata = models_resp.json()
    assert mdata["runtime"]["ollama"]["available"] is True
    assert model_name in mdata["runtime"]["ollama"]["installed_models"]

    # Live local conversational chat via Central Orchestrator + Ollama (TEST 03 & TEST 24)
    chat_resp = client.post(
        "/api/v1/chat",
        headers=desktop_headers,
        json={
            "instruction": "Summarize overdue supplier invoice INV-2026-0814 and competitor Kestrel Commerce change.",
            "workspace_scope": "BUSINESS",
            "use_local_llm": True,
        },
    )
    assert chat_resp.status_code == 200, chat_resp.text
    cdata = chat_resp.json()
    assert cdata["inference"]["live_llm_used"] is True
    assert cdata["inference"]["inference_mode"] == "OLLAMA_LOCAL"
    assert len(cdata["reply"]) > 20

    # Benchmark installed model (TEST 02 / Model Manager)
    bench_resp = client.post(
        "/api/v1/models/benchmark",
        headers=desktop_headers,
        json={"model_name": model_name, "task_category": "business_analysis"},
    )
    assert bench_resp.status_code == 200
    bdata = bench_resp.json()
    assert bdata["ok"] is True
    assert bdata["latency_ms"] > 0
