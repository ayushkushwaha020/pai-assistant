from __future__ import annotations

import json
from datetime import datetime, timezone
from typing import Any

from sqlalchemy.orm import Session

from app.core.config import get_settings
from app.local_ai.client import LlamaCppClient, OllamaClient, get_system_resources
from app.models import InstalledModel, ModelBenchmark, ModelRegistry, SystemSetting


TASK_CATEGORIES = [
    "everyday_chat",
    "complex_reasoning",
    "business_analysis",
    "email_analysis",
    "structured_extraction",
    "code_generation",
    "security_analysis",
    "summarization",
    "embedding_generation",
]


def is_local_only_enforced(db: Session, organization_id: str) -> bool:
    setting = (
        db.query(SystemSetting)
        .filter(
            SystemSetting.organization_id == organization_id,
            SystemSetting.key == "local_only_mode",
        )
        .first()
    )
    if setting:
        return setting.value.lower() == "true"
    return get_settings().local_only_mode


async def sync_installed_models(db: Session) -> dict[str, Any]:
    """Refreshes InstalledModel rows from live local Ollama runtime."""
    settings = get_settings()
    client = OllamaClient(local_only=settings.local_only_mode)
    health = await client.check_health()
    llama_cpp_health = await LlamaCppClient().check_health()

    live_names = set(health.get("installed_models") or [])
    existing = {m.name: m for m in db.query(InstalledModel).all()}

    for detail in health.get("models_detail", []):
        name = detail.get("name")
        if not name:
            continue
        if name in existing:
            rec = existing[name]
            rec.installed = True
            rec.size_bytes = int(detail.get("size", 0))
            rec.digest = str(detail.get("digest", ""))
            rec.last_checked_at = datetime.now(timezone.utc)
        else:
            db.add(
                InstalledModel(
                    name=name,
                    runtime_provider="ollama",
                    size_bytes=int(detail.get("size", 0)),
                    digest=str(detail.get("digest", "")),
                    installed=True,
                )
            )

    for name, rec in existing.items():
        if name not in live_names:
            rec.installed = False
            rec.last_checked_at = datetime.now(timezone.utc)

    db.commit()
    return {
        "ollama": health,
        "llama_cpp": llama_cpp_health,
        "resources": get_system_resources(),
    }


def route_model_for_task(
    db: Session,
    *,
    organization_id: str,
    task_category: str,
    installed_names: list[str] | None = None,
) -> dict[str, Any]:
    """Benchmark- and hardware-aware local model selection."""
    settings = get_settings()
    local_only = is_local_only_enforced(db, organization_id)
    resources = get_system_resources()
    avail_ram = resources["available_ram_gb"]

    if installed_names is None:
        installed_names = [
            m.name for m in db.query(InstalledModel).filter(InstalledModel.installed.is_(True)).all()
        ]

    candidates = db.query(ModelRegistry).all()
    benchmarks = {
        (b.model_name, b.task_category): b
        for b in db.query(ModelBenchmark).order_by(ModelBenchmark.measured_at.desc()).all()
    }

    scored: list[tuple[float, ModelRegistry, bool]] = []
    for reg in candidates:
        is_inst = any(
            inst == reg.id or inst.split(":")[0] == reg.id.split(":")[0] and inst == reg.id
            for inst in installed_names
        ) or (reg.id in installed_names)
        tasks = json.loads(reg.recommended_tasks_json or "[]")
        task_match = 30.0 if task_category in tasks else 5.0
        ram_ok = reg.min_ram_gb <= max(avail_ram + 2.0, 4.0)
        if not ram_ok:
            continue
        bench = benchmarks.get((reg.id, task_category))
        bench_bonus = (bench.quality_score * 20.0 + min(bench.tokens_per_sec, 40.0) * 0.5) if bench else 0.0
        default_bonus = 10.0 if reg.is_default else 0.0
        installed_bonus = 100.0 if is_inst else 0.0
        # Prefer smaller efficient models when RAM is tight rather than blindly largest
        efficiency_bonus = max(0.0, 10.0 - reg.size_gb)
        score = installed_bonus + task_match + bench_bonus + default_bonus + efficiency_bonus
        scored.append((score, reg, is_inst))

    scored.sort(key=lambda item: item[0], reverse=True)
    if scored:
        _, chosen, chosen_installed = scored[0]
        selected_id = chosen.id
        provider = chosen.runtime_provider
    else:
        selected_id = settings.default_model
        chosen_installed = selected_id in installed_names
        provider = "ollama"

    return {
        "selected_model": selected_id,
        "provider": provider,
        "task_category": task_category,
        "installed_locally": chosen_installed,
        "local_only_enforced": local_only,
        "cloud_fallback_allowed": False,
        "available_ram_gb": avail_ram,
        "reason": (
            f"Selected local {selected_id} ({provider}) for {task_category} "
            f"[installed={chosen_installed}, avail_ram={avail_ram}GB, local_only={local_only}]"
        ),
    }


async def generate_local_response(
    db: Session,
    *,
    organization_id: str,
    task_category: str,
    system_prompt: str,
    user_prompt: str,
    preferred_model: str | None = None,
) -> dict[str, Any]:
    """Routes to local Ollama strictly enforcing local-only policy and honest fallback reporting."""
    local_only = is_local_only_enforced(db, organization_id)
    client = OllamaClient(local_only=local_only)
    health = await client.check_health()
    installed = health.get("installed_models") or []

    routing = route_model_for_task(
        db,
        organization_id=organization_id,
        task_category=task_category,
        installed_names=installed,
    )
    target_model = preferred_model or routing["selected_model"]

    # Cloud-guard: strictly prevent cloud tags or non-local routing when local-only enforced
    if local_only and (":cloud" in target_model.lower() or "openai" in target_model.lower()):
        raise PermissionError("Remote/cloud inference is disabled in enforced Local-Only Mode.")

    if not health.get("available"):
        return {
            "live_llm_used": False,
            "inference_mode": "OLLAMA_UNAVAILABLE_GROUNDED_FALLBACK",
            "model_used": target_model,
            "routing": routing,
            "error": health.get("error"),
            "content": None,
            "latency_ms": 0.0,
        }

    if target_model not in installed and installed:
        target_model = installed[0]
    elif target_model not in installed:
        return {
            "live_llm_used": False,
            "inference_mode": "MODEL_NOT_INSTALLED_GROUNDED_FALLBACK",
            "model_used": target_model,
            "routing": routing,
            "error": f"No local Ollama model installed yet (recommended: {target_model}).",
            "content": None,
            "latency_ms": 0.0,
        }

    res = await client.chat(
        model=target_model,
        system_prompt=system_prompt,
        user_prompt=user_prompt,
    )
    if res.get("ok"):
        return {
            "live_llm_used": True,
            "inference_mode": "OLLAMA_LOCAL",
            "model_used": target_model,
            "routing": routing,
            "content": res["content"],
            "tokens_per_sec": res.get("tokens_per_sec", 0.0),
            "latency_ms": res.get("latency_ms", 0.0),
            "error": None,
        }

    return {
        "live_llm_used": False,
        "inference_mode": f"OLLAMA_ERROR_{res.get('status', 'FAILED')}",
        "model_used": target_model,
        "routing": routing,
        "content": None,
        "latency_ms": res.get("latency_ms", 0.0),
        "error": res.get("error"),
    }


async def run_model_benchmark(db: Session, model_name: str, task_category: str = "business_analysis") -> dict[str, Any]:
    """Benchmarks a local installed model or accurately reports unavailability."""
    client = OllamaClient(local_only=True)
    health = await client.check_health()
    if not health.get("available"):
        return {
            "ok": False,
            "status": "RUNTIME_UNAVAILABLE",
            "error": health.get("error"),
        }
    if model_name not in (health.get("installed_models") or []):
        return {
            "ok": False,
            "status": "MODEL_NOT_INSTALLED",
            "error": f"Model '{model_name}' is not installed locally in Ollama.",
        }

    prompt = (
        "Summarize in 2 concise sentences: Invoice INV-2026-0814 ($14,850) is 12 days overdue "
        "and blocking order ORD-9041 ($35,880). Recommend human-approved supplier follow-up."
    )
    res = await client.chat(
        model=model_name,
        system_prompt="You are a concise enterprise operations analyst. Reply strictly based on provided facts.",
        user_prompt=prompt,
        timeout_seconds=60.0,
    )
    if not res.get("ok"):
        return {"ok": False, "status": res.get("status"), "error": res.get("error")}

    text = res.get("content", "")
    # Groundedness check on key facts
    hits = sum(1 for kw in ["14,850", "INV-2026-0814", "ORD-9041", "follow-up"] if kw.lower() in text.lower())
    quality = round(min(1.0, 0.4 + 0.15 * hits), 2)
    bench = ModelBenchmark(
        model_name=model_name,
        task_category=task_category,
        tokens_per_sec=res.get("tokens_per_sec", 0.0),
        latency_ms=res.get("latency_ms", 0.0),
        quality_score=quality,
        status="MEASURED",
    )
    db.add(bench)
    db.commit()
    db.refresh(bench)
    return {
        "ok": True,
        "benchmark_id": bench.id,
        "model_name": model_name,
        "task_category": task_category,
        "tokens_per_sec": bench.tokens_per_sec,
        "latency_ms": bench.latency_ms,
        "quality_score": bench.quality_score,
        "sample_output": text,
    }
