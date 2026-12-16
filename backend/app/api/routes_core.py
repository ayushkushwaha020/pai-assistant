from __future__ import annotations

import hmac
import json
from typing import Any

from fastapi import APIRouter, Depends, HTTPException, Query, status
from pydantic import BaseModel, Field
from sqlalchemy.orm import Session

from app.agents.orchestrator import orchestrate_instruction
from app.api.deps import get_current_claims, require_desktop_session
from app.core.config import get_settings
from app.core.dpapi import key_protection_mode
from app.core.security import (
    CredentialVault,
    TokenClaims,
    hash_passcode,
    issue_session_token,
    verify_passcode,
)
from app.database.session import get_db
from app.local_ai.client import OllamaClient, get_system_resources
from app.local_ai.router import (
    is_local_only_enforced,
    route_model_for_task,
    run_model_benchmark,
    sync_installed_models,
)
from app.models import (
    Agent,
    AgentRun,
    Conversation,
    InstalledModel,
    Message,
    MessageSource,
    ModelBenchmark,
    ModelRegistry,
    Organization,
    OrganizationMember,
    SystemSetting,
)
from app.permissions.policy import get_system_flags

router = APIRouter()


class DesktopSessionRequest(BaseModel):
    user_id: str = "usr-owner-01"
    organization_id: str = "org-nova-commerce"
    launch_token: str | None = None
    passcode: str | None = None


class PasscodeSetupRequest(BaseModel):
    new_passcode: str = Field(..., min_length=6, max_length=128)
    launch_token: str | None = None
    current_passcode: str | None = None


class ChatRequest(BaseModel):
    instruction: str = Field(..., min_length=1, max_length=8000)
    conversation_id: str | None = None
    workspace_scope: str = "BUSINESS"
    explicit_clearance_granted: bool = False
    use_local_llm: bool = True


class ModelPullRequest(BaseModel):
    model_name: str = Field(..., min_length=2, max_length=128)


class ModelBenchmarkRequest(BaseModel):
    model_name: str
    task_category: str = "business_analysis"


class DefaultModelRequest(BaseModel):
    model_name: str


class AgentRunRequest(BaseModel):
    instruction: str = Field(default="Run standard domain inspection", min_length=1)
    workspace_scope: str = "BUSINESS"


class SettingsPatchRequest(BaseModel):
    operating_mode: str | None = None
    local_only_mode: bool | None = None
    auto_approve_level1: bool | None = None
    emergency_paused: bool | None = None


@router.get("/health")
async def health_check(db: Session = Depends(get_db)) -> dict[str, Any]:
    settings = get_settings()
    ollama = await OllamaClient(local_only=settings.local_only_mode).check_health()
    flags = get_system_flags(db, settings.default_organization_id)
    return {
        "status": "ok",
        "product": settings.app_name,
        "version": settings.version,
        "backend_host": settings.backend_host,
        "operating_mode": flags.get("operating_mode"),
        "local_only_mode": flags.get("local_only_mode") == "true",
        "emergency_paused": flags.get("emergency_paused") == "true",
        "key_protection_mode": key_protection_mode(),
        "strict_desktop_auth": True,
        "ollama_available": ollama.get("available", False),
        "installed_models": ollama.get("installed_models", []),
    }


@router.get("/auth/status")
def get_auth_status(db: Session = Depends(get_db)) -> dict[str, Any]:
    settings = get_settings()
    passcode_row = (
        db.query(SystemSetting)
        .filter(
            SystemSetting.organization_id == settings.default_organization_id,
            SystemSetting.key == "desktop_passcode_hash",
        )
        .first()
    )
    return {
        "strict_desktop_auth": True,
        "passcode_configured": bool(passcode_row and passcode_row.value),
        "key_protection_mode": key_protection_mode(),
    }


@router.post("/auth/setup-passcode")
def setup_desktop_passcode(
    req: PasscodeSetupRequest, db: Session = Depends(get_db)
) -> dict[str, Any]:
    """Configures or rotates the local desktop passcode; requires valid launch_token or current_passcode."""
    settings = get_settings()
    org_id = settings.default_organization_id
    vault = CredentialVault()
    expected_launch = vault.get_or_create_desktop_launch_token()

    passcode_row = (
        db.query(SystemSetting)
        .filter(
            SystemSetting.organization_id == org_id,
            SystemSetting.key == "desktop_passcode_hash",
        )
        .first()
    )

    launch_ok = bool(
        req.launch_token and hmac.compare_digest(req.launch_token, expected_launch)
    )
    current_ok = bool(
        passcode_row
        and req.current_passcode
        and verify_passcode(req.current_passcode, passcode_row.value)
    )
    if not (launch_ok or current_ok):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Setting or changing desktop passcode requires a valid launch_token or current_passcode.",
        )

    encoded = hash_passcode(req.new_passcode)
    if passcode_row:
        passcode_row.value = encoded
        passcode_row.updated_by = "owner"
    else:
        db.add(
            SystemSetting(
                organization_id=org_id,
                key="desktop_passcode_hash",
                value=encoded,
                updated_by="owner",
            )
        )
    db.commit()
    return {"passcode_configured": True}


@router.post("/auth/desktop-session")
def create_desktop_session(
    req: DesktopSessionRequest, db: Session = Depends(get_db)
) -> dict[str, Any]:
    """Issues a signed desktop token ONLY after verifying DPAPI-sealed launch_token or user passcode."""
    vault = CredentialVault()
    expected_launch = vault.get_or_create_desktop_launch_token()
    launch_ok = bool(
        req.launch_token and hmac.compare_digest(req.launch_token, expected_launch)
    )

    settings = get_settings()
    passcode_row = (
        db.query(SystemSetting)
        .filter(
            SystemSetting.organization_id == settings.default_organization_id,
            SystemSetting.key == "desktop_passcode_hash",
        )
        .first()
    )
    passcode_ok = bool(
        passcode_row
        and req.passcode
        and verify_passcode(req.passcode, passcode_row.value)
    )

    if not (launch_ok or passcode_ok):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Desktop authentication failed: provide a valid launch_token or user passcode.",
        )

    member = (
        db.query(OrganizationMember)
        .filter(
            OrganizationMember.organization_id == req.organization_id,
            OrganizationMember.user_id == req.user_id,
        )
        .first()
    )
    if not member:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="User is not a member of the requested organization.",
        )

    org = db.get(Organization, req.organization_id)
    token = issue_session_token(
        user_id=req.user_id,
        organization_id=req.organization_id,
        role=member.role_name,
        token_type="desktop",
        scopes=["*"],
        ttl_seconds=43200,
    )
    return {
        "access_token": token,
        "token_type": "bearer",
        "user_id": req.user_id,
        "organization_id": req.organization_id,
        "organization_name": org.name if org else req.organization_id,
        "role": member.role_name,
        "key_protection_mode": key_protection_mode(),
    }


@router.get("/auth/me")
def get_me(claims: TokenClaims = Depends(get_current_claims), db: Session = Depends(get_db)) -> dict[str, Any]:
    org = db.get(Organization, claims.organization_id)
    return {
        "user_id": claims.user_id,
        "organization_id": claims.organization_id,
        "organization_name": org.name if org else claims.organization_id,
        "role": claims.role,
        "token_type": claims.token_type,
        "device_id": claims.device_id,
        "scopes": claims.scopes,
    }


@router.post("/chat")
async def chat_endpoint(
    req: ChatRequest,
    claims: TokenClaims = Depends(get_current_claims),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    return await orchestrate_instruction(
        db,
        organization_id=claims.organization_id,
        user_id=claims.user_id,
        user_role=claims.role,
        instruction=req.instruction,
        conversation_id=req.conversation_id,
        workspace_scope=req.workspace_scope,
        explicit_clearance_granted=req.explicit_clearance_granted,
        use_local_llm=req.use_local_llm,
    )


@router.get("/conversations")
def list_conversations(
    claims: TokenClaims = Depends(get_current_claims), db: Session = Depends(get_db)
) -> list[dict[str, Any]]:
    convs = (
        db.query(Conversation)
        .filter(Conversation.organization_id == claims.organization_id)
        .order_by(Conversation.updated_at.desc())
        .all()
    )
    return [
        {
            "id": c.id,
            "title": c.title,
            "workspace_scope": c.workspace_scope,
            "created_at": c.created_at.isoformat(),
        }
        for c in convs
    ]


@router.get("/conversations/{conversation_id}")
def get_conversation_detail(
    conversation_id: str,
    claims: TokenClaims = Depends(get_current_claims),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    conv = (
        db.query(Conversation)
        .filter(
            Conversation.id == conversation_id,
            Conversation.organization_id == claims.organization_id,
        )
        .first()
    )
    if not conv:
        raise HTTPException(status_code=404, detail="Conversation not found in organization.")
    msgs = (
        db.query(Message)
        .filter(Message.conversation_id == conv.id)
        .order_by(Message.created_at.asc())
        .all()
    )
    out = []
    for m in msgs:
        srcs = db.query(MessageSource).filter(MessageSource.message_id == m.id).all()
        out.append(
            {
                "id": m.id,
                "role": m.role,
                "agent_id": m.agent_id,
                "model_used": m.model_used,
                "content": m.content,
                "structured": json.loads(m.structured_json) if m.structured_json else None,
                "sources": [
                    {
                        "source_type": s.source_type,
                        "source_id": s.source_id,
                        "title": s.title,
                        "excerpt": s.excerpt,
                        "provenance": s.provenance,
                    }
                    for s in srcs
                ],
                "created_at": m.created_at.isoformat(),
            }
        )
    return {"id": conv.id, "title": conv.title, "messages": out}


@router.get("/agents")
def list_agents(
    claims: TokenClaims = Depends(get_current_claims), db: Session = Depends(get_db)
) -> list[dict[str, Any]]:
    agents = (
        db.query(Agent)
        .filter(Agent.organization_id == claims.organization_id)
        .all()
    )
    return [
        {
            "id": a.id,
            "name": a.name,
            "purpose": a.purpose,
            "version": a.version,
            "status": a.status,
            "max_autonomy_level": a.max_autonomy_level,
            "enabled_tools": json.loads(a.enabled_tools_json or "[]"),
            "assigned_task_category": a.assigned_task_category,
            "preferred_model": a.preferred_model,
        }
        for a in agents
    ]


@router.post("/agents/{agent_id}/run")
async def run_specific_agent(
    agent_id: str,
    req: AgentRunRequest,
    claims: TokenClaims = Depends(get_current_claims),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    from app.agents.base import AgentContext
    from app.agents.cyber import run_cyber_agent
    from app.agents.executive import run_executive_agent
    from app.agents.market import run_market_agent
    from app.agents.operations import run_operations_agent
    from app.agents.personal import run_personal_agent
    from app.agents.self_improvement import run_self_improvement_agent
    from app.agents.workspace import run_workspace_agent

    if agent_id == "orchestrator":
        return await orchestrate_instruction(
            db,
            organization_id=claims.organization_id,
            user_id=claims.user_id,
            user_role=claims.role,
            instruction=req.instruction,
            workspace_scope=req.workspace_scope,
        )

    ctx = AgentContext(
        organization_id=claims.organization_id,
        user_id=claims.user_id,
        user_role=claims.role,
        instruction=req.instruction,
        workspace_scope=req.workspace_scope,
    )
    runners = {
        "executive_intelligence": lambda: run_executive_agent(db, ctx),
        "personal_assistant": lambda: run_personal_agent(db, ctx),
        "workspace_intelligence": lambda: run_workspace_agent(db, ctx),
        "cyber_defense": lambda: run_cyber_agent(db, ctx),
        "market_intelligence": lambda: run_market_agent(db, ctx),
        "autonomous_operations": lambda: run_operations_agent(db, ctx),
        "self_improvement": lambda: run_self_improvement_agent(db, ctx),
    }
    if agent_id not in runners:
        raise HTTPException(status_code=404, detail=f"Unknown agent '{agent_id}'.")
    res = runners[agent_id]()
    run = AgentRun(
        organization_id=claims.organization_id,
        user_id=claims.user_id,
        agent_id=agent_id,
        agent_version="1.0.0",
        instruction=req.instruction,
        model_used="deterministic-agent-tool",
        inference_mode="STRUCTURED_AGENT",
        status=res.status,
        latency_ms=12.0,
        output_summary=res.summary,
        structured_result_json=json.dumps(res.to_dict()),
    )
    db.add(run)
    db.commit()
    return {"run_id": run.id, **res.to_dict()}


@router.get("/agent-runs")
def list_agent_runs(
    claims: TokenClaims = Depends(get_current_claims), db: Session = Depends(get_db)
) -> list[dict[str, Any]]:
    runs = (
        db.query(AgentRun)
        .filter(AgentRun.organization_id == claims.organization_id)
        .order_by(AgentRun.created_at.desc())
        .limit(30)
        .all()
    )
    return [
        {
            "id": r.id,
            "agent_id": r.agent_id,
            "agent_version": r.agent_version,
            "instruction": r.instruction,
            "model_used": r.model_used,
            "inference_mode": r.inference_mode,
            "status": r.status,
            "latency_ms": r.latency_ms,
            "output_summary": r.output_summary,
            "created_at": r.created_at.isoformat(),
        }
        for r in runs
    ]


@router.get("/models")
async def get_models_overview(
    task_category: str = Query(default="business_analysis"),
    claims: TokenClaims = Depends(get_current_claims),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    runtime = await sync_installed_models(db)
    installed = {m.name: m for m in db.query(InstalledModel).filter(InstalledModel.installed.is_(True)).all()}
    registry = db.query(ModelRegistry).all()
    benchmarks = (
        db.query(ModelBenchmark)
        .order_by(ModelBenchmark.measured_at.desc())
        .limit(20)
        .all()
    )
    routing = route_model_for_task(
        db,
        organization_id=claims.organization_id,
        task_category=task_category,
        installed_names=list(installed.keys()),
    )
    return {
        "runtime": runtime,
        "local_only_enforced": is_local_only_enforced(db, claims.organization_id),
        "routing_recommendation": routing,
        "catalog": [
            {
                "id": r.id,
                "family": r.family,
                "version": r.version,
                "size_gb": r.size_gb,
                "quantization": r.quantization,
                "context_window": r.context_window,
                "min_ram_gb": r.min_ram_gb,
                "min_vram_gb": r.min_vram_gb,
                "runtime_provider": r.runtime_provider,
                "license_name": r.license_name,
                "recommended_tasks": json.loads(r.recommended_tasks_json or "[]"),
                "is_default": r.is_default,
                "installed": r.id in installed,
            }
            for r in registry
        ],
        "installed_live": [
            {
                "name": m.name,
                "runtime_provider": m.runtime_provider,
                "size_bytes": m.size_bytes,
                "digest": m.digest,
            }
            for m in installed.values()
        ],
        "benchmarks": [
            {
                "id": b.id,
                "model_name": b.model_name,
                "task_category": b.task_category,
                "tokens_per_sec": b.tokens_per_sec,
                "latency_ms": b.latency_ms,
                "quality_score": b.quality_score,
                "status": b.status,
                "measured_at": b.measured_at.isoformat(),
            }
            for b in benchmarks
        ],
    }


@router.post("/models/download")
async def download_local_model(
    req: ModelPullRequest,
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    local_only = is_local_only_enforced(db, claims.organization_id)
    client = OllamaClient(local_only=local_only)
    try:
        res = await client.pull_model(req.model_name)
    except PermissionError as exc:
        raise HTTPException(status_code=403, detail=str(exc)) from exc
    if not res.get("ok"):
        raise HTTPException(status_code=503, detail=res.get("error", "Model pull failed."))
    await sync_installed_models(db)
    return res


@router.delete("/models/{model_name}")
async def delete_local_model(
    model_name: str,
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    client = OllamaClient(local_only=True)
    res = await client.delete_model(model_name)
    await sync_installed_models(db)
    return res


@router.post("/models/benchmark")
async def benchmark_local_model(
    req: ModelBenchmarkRequest,
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    return await run_model_benchmark(db, req.model_name, req.task_category)


@router.post("/models/default")
def set_default_model(
    req: DefaultModelRequest,
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    models = db.query(ModelRegistry).all()
    found = False
    for m in models:
        m.is_default = m.id == req.model_name
        if m.is_default:
            found = True
    if not found:
        raise HTTPException(status_code=404, detail=f"Model '{req.model_name}' not in registry.")
    db.commit()
    return {"default_model": req.model_name}


@router.get("/settings")
def get_settings_route(
    claims: TokenClaims = Depends(get_current_claims), db: Session = Depends(get_db)
) -> dict[str, Any]:
    flags = get_system_flags(db, claims.organization_id)
    return {
        "organization_id": claims.organization_id,
        "operating_mode": flags.get("operating_mode"),
        "local_only_mode": flags.get("local_only_mode") == "true",
        "auto_approve_level1": flags.get("auto_approve_level1") == "true",
        "emergency_paused": flags.get("emergency_paused") == "true",
        "resources": get_system_resources(),
    }


@router.patch("/settings")
def update_settings_route(
    req: SettingsPatchRequest,
    claims: TokenClaims = Depends(get_current_claims),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    # Mobile companion can toggle emergency_paused, but only desktop can change operating_mode / local_only
    if (req.operating_mode is not None or req.local_only_mode is not None or req.auto_approve_level1 is not None) and claims.token_type != "desktop":
        raise HTTPException(
            status_code=403,
            detail="Only authenticated desktop sessions may modify operating mode or security policy settings.",
        )

    updates: dict[str, str] = {}
    if req.operating_mode is not None:
        valid_modes = {"NORMAL", "LOCAL_PRIVACY", "READ_ONLY", "CONTROLLED_AUTOMATION", "DEVELOPER", "MAINTENANCE"}
        if req.operating_mode not in valid_modes:
            raise HTTPException(status_code=400, detail=f"Invalid operating mode '{req.operating_mode}'.")
        updates["operating_mode"] = req.operating_mode
    if req.local_only_mode is not None:
        updates["local_only_mode"] = str(req.local_only_mode).lower()
    if req.auto_approve_level1 is not None:
        updates["auto_approve_level1"] = str(req.auto_approve_level1).lower()
    if req.emergency_paused is not None:
        updates["emergency_paused"] = str(req.emergency_paused).lower()

    for k, v in updates.items():
        row = (
            db.query(SystemSetting)
            .filter(SystemSetting.organization_id == claims.organization_id, SystemSetting.key == k)
            .first()
        )
        if row:
            row.value = v
            row.updated_by = claims.user_id
        else:
            db.add(SystemSetting(organization_id=claims.organization_id, key=k, value=v, updated_by=claims.user_id))
    db.commit()
    return get_settings_route(claims=claims, db=db)
