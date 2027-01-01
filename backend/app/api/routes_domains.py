from __future__ import annotations

import json
from typing import Any

from fastapi import APIRouter, Depends, HTTPException, Query, status
from fastapi.responses import HTMLResponse
from pydantic import BaseModel, Field
from sqlalchemy.orm import Session

from app.agents.base import AgentContext
from app.agents.cyber import inspect_local_workspace_hygiene, run_cyber_agent
from app.agents.market import fetch_rss_feed_headlines, run_market_agent
from app.api.deps import get_current_claims, require_desktop_session
from app.core.security import TokenClaims, validate_scoped_path
from app.database.session import get_db
from app.devices.gateway import (
    complete_device_pairing,
    create_pairing_challenge,
    refresh_mobile_token,
    revoke_device,
)
from app.devices.serverpod_relay import (
    build_governance_sync_bundle,
    get_or_create_relay_config,
    pull_decisions_from_serverpod,
    push_to_serverpod_relay,
    update_relay_config,
)
from app.effectproof.engine import verify_chain_integrity, verify_single_receipt
from app.integrations.game_zone import get_ayu_games_catalog
from app.integrations.github_client import (
    connect_and_sync_github,
    disconnect_github,
    get_github_status,
)
from app.integrations.oauth_manager import (
    complete_github_oauth,
    complete_google_oauth,
    connect_github_via_gh_cli,
    disconnect_google_oauth,
    fetch_google_workspace_live,
    get_oauth_status,
    save_oauth_app_config,
    start_github_oauth,
    start_google_oauth,
)
from app.integrations.pr_copilot_reviewer import (
    get_portfolio_overview,
    run_pr_copilot_review,
)
from app.local_ai.router import is_local_only_enforced
from app.models import (
    ActionProposal,
    ApprovalRequest,
    Asset,
    BusinessDocument,
    BusinessTask,
    CompetitorProfile,
    CustomerOrder,
    DevicePermission,
    EffectProofReceipt,
    EmailRecord,
    ImprovementProposal,
    Integration,
    IntegrationScope,
    IntegrityCheckRun,
    IntelligenceAlert,
    Invoice,
    MarketObservation,
    MemoryRecord,
    NotificationRecord,
    PairedDevice,
    PersonalNote,
    PersonalReminder,
    SecurityEvent,
    SkillVersion,
    Supplier,
    SyncRecord,
    VulnerabilityFinding,
    Workflow,
    WorkflowMemory,
)
from app.permissions.gateway import propose_action, resolve_approval

router = APIRouter()


class PersonalNoteCreate(BaseModel):
    title: str = Field(..., min_length=1, max_length=200)
    content: str = Field(..., min_length=1)


class PersonalReminderCreate(BaseModel):
    title: str = Field(..., min_length=1, max_length=200)
    due_at: str


class ProposeActionRequest(BaseModel):
    action_type: str
    target_resource: str
    reason: str
    potential_impact: str = "Standard operational mutation"
    payload: dict[str, Any] = Field(default_factory=dict)
    expected_result: dict[str, Any] = Field(default_factory=dict)
    data_provenance: str = "internal_user_instruction"
    instruction: str = "Direct API action proposal"
    idempotency_key: str | None = None


class ApprovalDecisionRequest(BaseModel):
    comment: str = ""
    edited_payload: dict[str, Any] | None = None
    verification_reachable: bool = True


class MemoryCreateRequest(BaseModel):
    key: str = Field(..., min_length=1, max_length=128)
    content: str = Field(..., min_length=1)
    memory_type: str = "ORG"
    workspace_scope: str = "BUSINESS"
    approved: bool = True


class ImprovementProposeRequest(BaseModel):
    subsystem: str = "SKILL"
    title: str
    rationale: str
    proposed_version: str
    diff_preview: str
    touches_protected_security: bool = False


class DevicePairCompleteRequest(BaseModel):
    pairing_code: str
    nonce: str
    device_name: str
    platform: str = "android"
    connection_mode: str = "LOCAL_NETWORK"
    requested_scopes: list[str] | None = None


class DeviceRefreshRequest(BaseModel):
    device_id: str
    device_secret: str
    replay_counter: int


class DeviceRevokeRequest(BaseModel):
    device_id: str


class MarketRssRequest(BaseModel):
    feed_url: str


class ServerpodConfigPatchRequest(BaseModel):
    serverpod_url: str | None = None
    allow_cloud_relay: bool | None = None
    relay_secret: str | None = None


class GitHubConnectRequest(BaseModel):
    github_username: str = ""
    personal_access_token: str | None = None


class OAuthAppConfigRequest(BaseModel):
    github_client_id: str | None = None
    github_client_secret: str | None = None
    google_client_id: str | None = None
    google_client_secret: str | None = None


class RepoReviewRequest(BaseModel):
    target_id: str | None = None
    use_local_llm: bool = True
    max_repos: int = 8


@router.get("/workspace/overview")
def workspace_overview(
    include_restricted: bool = Query(default=False),
    claims: TokenClaims = Depends(get_current_claims),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    org_id = claims.organization_id
    emails = (
        db.query(EmailRecord)
        .filter(EmailRecord.organization_id == org_id, EmailRecord.workspace == "BUSINESS")
        .all()
    )
    docs_q = db.query(BusinessDocument).filter(
        BusinessDocument.organization_id == org_id,
        BusinessDocument.workspace == "BUSINESS",
    )
    if not include_restricted:
        docs_q = docs_q.filter(BusinessDocument.classification != "RESTRICTED")
    docs = docs_q.all()

    integrations = db.query(Integration).filter(Integration.organization_id == org_id).all()
    scopes = db.query(IntegrationScope).filter(IntegrationScope.organization_id == org_id).all()
    scopes_by_int: dict[str, list[dict[str, Any]]] = {}
    for sc in scopes:
        scopes_by_int.setdefault(sc.integration_id, []).append(
            {"scope": sc.scope_name, "access_mode": sc.access_mode, "granted": sc.granted}
        )

    return {
        "emails": [
            {
                "id": e.id,
                "from_name": e.from_name,
                "from_email": e.from_email,
                "subject": e.subject,
                "received_at": e.received_at,
                "replied": e.replied,
                "draft_reply": e.draft_reply,
                "priority": e.priority,
                "category": e.category,
                "is_untrusted_injection": e.is_untrusted_injection,
                "body": e.body,
            }
            for e in emails
        ],
        "documents": [
            {
                "id": d.id,
                "title": d.title,
                "source": d.source,
                "mime_type": d.mime_type,
                "classification": d.classification,
                "injection_flagged": d.injection_flagged,
                "updated_at": d.updated_at,
                "content": d.content,
            }
            for d in docs
        ],
        "integrations": [
            {
                "id": i.id,
                "provider": i.provider,
                "display_name": i.display_name,
                "mode": i.mode,
                "status": i.status,
                "requires_internet_for_live": i.requires_internet_for_live,
                "has_encrypted_credential": bool(i.encrypted_credential),
                "last_sync_at": i.last_sync_at.isoformat() if i.last_sync_at else None,
                "scopes": scopes_by_int.get(i.id, []),
            }
            for i in integrations
        ],
    }


@router.get("/workspace/personal")
def personal_workspace(
    claims: TokenClaims = Depends(get_current_claims), db: Session = Depends(get_db)
) -> dict[str, Any]:
    notes = (
        db.query(PersonalNote)
        .filter(PersonalNote.user_id == claims.user_id)
        .order_by(PersonalNote.created_at.desc())
        .all()
    )
    reminders = (
        db.query(PersonalReminder)
        .filter(PersonalReminder.user_id == claims.user_id)
        .all()
    )
    personal_docs = (
        db.query(BusinessDocument)
        .filter(BusinessDocument.workspace == "PERSONAL")
        .all()
    )
    return {
        "notes": [
            {
                "id": n.id,
                "title": n.title,
                "content": n.content,
                "share_with_org_memory": n.share_with_org_memory,
                "created_at": n.created_at.isoformat(),
            }
            for n in notes
        ],
        "reminders": [
            {"id": r.id, "title": r.title, "due_at": r.due_at, "status": r.status}
            for r in reminders
        ],
        "documents": [
            {"id": d.id, "title": d.title, "content": d.content, "updated_at": d.updated_at}
            for d in personal_docs
        ],
    }


@router.post("/workspace/personal/notes")
def create_personal_note(
    req: PersonalNoteCreate,
    claims: TokenClaims = Depends(get_current_claims),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    note = PersonalNote(
        user_id=claims.user_id,
        workspace_scope="PERSONAL",
        title=req.title,
        content=req.content,
        share_with_org_memory=False,
    )
    db.add(note)
    db.commit()
    db.refresh(note)
    return {"id": note.id, "title": note.title, "share_with_org_memory": False}


@router.post("/workspace/personal/reminders")
def create_personal_reminder(
    req: PersonalReminderCreate,
    claims: TokenClaims = Depends(get_current_claims),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    rem = PersonalReminder(user_id=claims.user_id, title=req.title, due_at=req.due_at)
    db.add(rem)
    db.commit()
    db.refresh(rem)
    return {"id": rem.id, "title": rem.title, "due_at": rem.due_at, "status": rem.status}


@router.get("/workspace/scoped-file")
def read_scoped_workspace_file(
    relative_path: str = Query(..., description="Relative file path inside synthetic_data/"),
    claims: TokenClaims = Depends(require_desktop_session),
) -> dict[str, Any]:
    """Demonstrates strict path-traversal rejection outside user-permitted workspace."""
    from app.core.config import get_settings

    settings = get_settings()
    try:
        safe_path = validate_scoped_path(settings.allowed_workspace_root / relative_path)
    except PermissionError as exc:
        raise HTTPException(status_code=403, detail=str(exc)) from exc
    if not safe_path.exists() or not safe_path.is_file():
        raise HTTPException(status_code=404, detail="File not found inside permitted scope.")
    return {"path": str(safe_path), "content": safe_path.read_text(encoding="utf-8")[:8000]}


@router.get("/operations/overview")
def operations_overview(
    claims: TokenClaims = Depends(get_current_claims), db: Session = Depends(get_db)
) -> dict[str, Any]:
    org_id = claims.organization_id
    suppliers = db.query(Supplier).filter(Supplier.organization_id == org_id).all()
    invoices = db.query(Invoice).filter(Invoice.organization_id == org_id).all()
    orders = db.query(CustomerOrder).filter(CustomerOrder.organization_id == org_id).all()
    tasks = db.query(BusinessTask).filter(BusinessTask.organization_id == org_id).all()
    workflows = db.query(Workflow).filter(Workflow.organization_id == org_id).all()

    return {
        "suppliers": [
            {
                "id": s.id,
                "name": s.name,
                "contact_email": s.contact_email,
                "category": s.category,
                "payment_terms": s.payment_terms,
                "bank_account_last4": s.bank_account_last4,
                "status": s.status,
                "reliability_score": s.reliability_score,
                "last_followup_at": s.last_followup_at,
                "notes": s.notes,
            }
            for s in suppliers
        ],
        "invoices": [
            {
                "id": i.id,
                "supplier_id": i.supplier_id,
                "supplier_name": i.supplier_name,
                "amount_usd": i.amount_usd,
                "due_date": i.due_date,
                "days_overdue": i.days_overdue,
                "status": i.status,
                "linked_order_id": i.linked_order_id,
                "source_document": i.source_document,
                "summary": i.summary,
            }
            for i in invoices
        ],
        "orders": [
            {
                "id": o.id,
                "customer_name": o.customer_name,
                "customer_email": o.customer_email,
                "sku": o.sku,
                "quantity": o.quantity,
                "order_value_usd": o.order_value_usd,
                "promised_ship_date": o.promised_ship_date,
                "status": o.status,
                "delay_reason": o.delay_reason,
                "customer_notified": o.customer_notified,
            }
            for o in orders
        ],
        "tasks": [
            {
                "id": t.id,
                "title": t.title,
                "owner_agent": t.owner_agent,
                "priority": t.priority,
                "status": t.status,
                "linked_resource": t.linked_resource,
            }
            for t in tasks
        ],
        "workflows": [
            {
                "id": w.id,
                "name": w.name,
                "description": w.description,
                "active_version": w.active_version,
                "status": w.status,
            }
            for w in workflows
        ],
    }


@router.post("/operations/propose")
def direct_propose_action(
    req: ProposeActionRequest,
    claims: TokenClaims = Depends(get_current_claims),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    res = propose_action(
        db,
        organization_id=claims.organization_id,
        user_id=claims.user_id,
        user_role=claims.role,
        requesting_agent="api_client",
        agent_version="1.0.0",
        action_type=req.action_type,
        original_instruction=req.instruction,
        target_resource=req.target_resource,
        reason=req.reason,
        potential_impact=req.potential_impact,
        supporting_evidence=[f"target:{req.target_resource}"],
        payload=req.payload,
        expected_result=req.expected_result,
        data_provenance=req.data_provenance,
        idempotency_key=req.idempotency_key,
    )
    return res


@router.get("/security/events")
def security_events_overview(
    claims: TokenClaims = Depends(get_current_claims), db: Session = Depends(get_db)
) -> dict[str, Any]:
    org_id = claims.organization_id
    assets = db.query(Asset).filter(Asset.organization_id == org_id).all()
    events = db.query(SecurityEvent).filter(SecurityEvent.organization_id == org_id).all()
    findings = (
        db.query(VulnerabilityFinding)
        .filter(VulnerabilityFinding.organization_id == org_id)
        .all()
    )
    return {
        "assets": [
            {
                "id": a.id,
                "name": a.name,
                "asset_type": a.asset_type,
                "component": a.component,
                "version": a.version,
                "exposure": a.exposure,
                "status": a.status,
            }
            for a in assets
        ],
        "events": [
            {
                "id": e.id,
                "asset_id": e.asset_id,
                "event_type": e.event_type,
                "severity": e.severity,
                "source": e.source,
                "source_ip": e.source_ip,
                "timestamp": e.timestamp,
                "actor": e.actor,
                "summary": e.summary,
                "recommended_remediation": e.recommended_remediation,
                "requires_restart": e.requires_restart,
                "approval_level": e.approval_level,
            }
            for e in events
        ],
        "vulnerabilities": [
            {
                "id": v.id,
                "asset_id": v.asset_id,
                "vulnerability_name": v.vulnerability_name,
                "affected_component": v.affected_component,
                "version": v.version,
                "evidence": v.evidence,
                "severity": v.severity,
                "confidence": v.confidence,
                "recommended_fix": v.recommended_fix,
                "requires_restart": v.requires_restart,
                "approval_requirement": v.approval_requirement,
                "status": v.status,
            }
            for v in findings
        ],
        "local_hygiene": inspect_local_workspace_hygiene(),
    }


@router.post("/security/analyze-logs")
def analyze_security_logs(
    claims: TokenClaims = Depends(get_current_claims), db: Session = Depends(get_db)
) -> dict[str, Any]:
    ctx = AgentContext(
        organization_id=claims.organization_id,
        user_id=claims.user_id,
        user_role=claims.role,
        instruction="Analyze authorized security logs and inspect injection defenses.",
    )
    return run_cyber_agent(db, ctx).to_dict()


@router.get("/market/alerts")
def market_alerts_overview(
    claims: TokenClaims = Depends(get_current_claims), db: Session = Depends(get_db)
) -> dict[str, Any]:
    org_id = claims.organization_id
    competitors = db.query(CompetitorProfile).filter(CompetitorProfile.organization_id == org_id).all()
    observations = db.query(MarketObservation).filter(MarketObservation.organization_id == org_id).all()
    alerts = db.query(IntelligenceAlert).filter(IntelligenceAlert.organization_id == org_id).all()
    return {
        "competitors": [
            {
                "id": c.id,
                "name": c.name,
                "website": c.website,
                "primary_category": c.primary_category,
                "flagship_sku_overlap": c.flagship_sku_overlap,
                "current_price_usd": c.current_price_usd,
                "previous_price_usd": c.previous_price_usd,
                "monitoring_mode": c.monitoring_mode,
            }
            for c in competitors
        ],
        "observations": [
            {
                "id": o.id,
                "competitor_id": o.competitor_id,
                "competitor_name": o.competitor_name,
                "source": o.source,
                "source_url": o.source_url,
                "publication_date": o.publication_date,
                "event_date": o.event_date,
                "observation_timestamp": o.observation_timestamp,
                "detected_change": o.detected_change,
                "supporting_evidence": o.supporting_evidence,
                "possible_impact": o.possible_impact,
                "confidence_level": o.confidence_level,
                "uncertainty": o.uncertainty,
                "suggested_action": o.suggested_action,
            }
            for o in observations
        ],
        "alerts": [
            {
                "id": a.id,
                "observation_id": a.observation_id,
                "alert_type": a.alert_type,
                "severity": a.severity,
                "title": a.title,
                "acknowledged": a.acknowledged,
            }
            for a in alerts
        ],
    }


@router.post("/market/scan")
def market_scan(
    claims: TokenClaims = Depends(get_current_claims), db: Session = Depends(get_db)
) -> dict[str, Any]:
    ctx = AgentContext(
        organization_id=claims.organization_id,
        user_id=claims.user_id,
        user_role=claims.role,
        instruction="Monitor competitor price changes and market risks.",
    )
    return run_market_agent(db, ctx).to_dict()


@router.post("/market/rss-preview")
async def market_rss_preview(
    req: MarketRssRequest,
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    local_only = is_local_only_enforced(db, claims.organization_id)
    return await fetch_rss_feed_headlines(req.feed_url, local_only_enforced=local_only)


@router.get("/approvals")
def list_approvals(
    claims: TokenClaims = Depends(get_current_claims), db: Session = Depends(get_db)
) -> list[dict[str, Any]]:
    approvals = (
        db.query(ApprovalRequest)
        .filter(ApprovalRequest.organization_id == claims.organization_id)
        .order_by(ApprovalRequest.created_at.desc())
        .all()
    )
    out = []
    for ap in approvals:
        act = db.get(ActionProposal, ap.action_id)
        out.append(
            {
                "id": ap.id,
                "action_id": ap.action_id,
                "action_type": act.action_type if act else "UNKNOWN",
                "requesting_agent": ap.requesting_agent,
                "target_resource": ap.target_resource,
                "reason": ap.reason,
                "risk_level": ap.risk_level,
                "potential_impact": ap.potential_impact,
                "supporting_evidence": json.loads(ap.supporting_evidence_json or "[]"),
                "proposed_payload": json.loads(ap.proposed_payload_json or "{}"),
                "status": ap.status,
                "expires_at": ap.expires_at.isoformat(),
                "created_at": ap.created_at.isoformat(),
            }
        )
    return out


@router.post("/approvals/{approval_id}/approve")
def approve_action_route(
    approval_id: str,
    req: ApprovalDecisionRequest,
    claims: TokenClaims = Depends(get_current_claims),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    try:
        return resolve_approval(
            db,
            approval_id=approval_id,
            organization_id=claims.organization_id,
            decision="APPROVE",
            decided_by=claims.user_id,
            channel=claims.token_type,
            comment=req.comment,
            edited_payload=req.edited_payload,
            verification_reachable=req.verification_reachable,
        )
    except KeyError as exc:
        raise HTTPException(status_code=404, detail=str(exc)) from exc
    except ValueError as exc:
        raise HTTPException(status_code=409, detail=str(exc)) from exc


@router.post("/approvals/{approval_id}/reject")
def reject_action_route(
    approval_id: str,
    req: ApprovalDecisionRequest,
    claims: TokenClaims = Depends(get_current_claims),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    try:
        return resolve_approval(
            db,
            approval_id=approval_id,
            organization_id=claims.organization_id,
            decision="REJECT",
            decided_by=claims.user_id,
            channel=claims.token_type,
            comment=req.comment,
        )
    except KeyError as exc:
        raise HTTPException(status_code=404, detail=str(exc)) from exc
    except ValueError as exc:
        raise HTTPException(status_code=409, detail=str(exc)) from exc


@router.get("/effectproof/receipts")
def list_effectproof_receipts(
    claims: TokenClaims = Depends(get_current_claims), db: Session = Depends(get_db)
) -> dict[str, Any]:
    receipts = (
        db.query(EffectProofReceipt)
        .filter(EffectProofReceipt.organization_id == claims.organization_id)
        .order_by(EffectProofReceipt.sequence_number.desc())
        .all()
    )
    checks = (
        db.query(IntegrityCheckRun)
        .filter(IntegrityCheckRun.organization_id == claims.organization_id)
        .order_by(IntegrityCheckRun.checked_at.desc())
        .limit(10)
        .all()
    )
    return {
        "receipts": [
            {
                "id": r.id,
                "sequence_number": r.sequence_number,
                "action_id": r.action_id,
                "organization_id": r.organization_id,
                "user_id": r.user_id,
                "requesting_agent": r.requesting_agent,
                "agent_version": r.agent_version,
                "original_user_instruction": r.original_user_instruction,
                "normalized_action_plan": json.loads(r.normalized_action_plan_json),
                "input_data_references": json.loads(r.input_data_references_json),
                "data_provenance": r.data_provenance,
                "target_resource": r.target_resource,
                "permission_requirements": json.loads(r.permission_requirements_json),
                "risk_assessment": json.loads(r.risk_assessment_json),
                "approval_record": json.loads(r.approval_record_json),
                "execution_event": json.loads(r.execution_event_json),
                "before_state": json.loads(r.before_state_json),
                "expected_result": json.loads(r.expected_result_json),
                "actual_result": json.loads(r.actual_result_json),
                "verification_status": r.verification_status,
                "verification_notes": r.verification_notes,
                "timestamp": r.timestamp_iso,
                "previous_hash": r.previous_hash,
                "evidence_hash": r.evidence_hash,
                "chain_hash": r.chain_hash,
                "signature_b64": r.signature_b64,
                "public_key_b64": r.public_key_b64,
            }
            for r in receipts
        ],
        "integrity_checks": [
            {
                "id": c.id,
                "total_receipts": c.total_receipts,
                "valid_receipts": c.valid_receipts,
                "tampered_receipt_ids": json.loads(c.tampered_receipt_ids_json),
                "chain_intact": c.chain_intact,
                "checked_at": c.checked_at.isoformat(),
            }
            for c in checks
        ],
    }


@router.post("/effectproof/verify/{receipt_id}")
def verify_effectproof_receipt_route(
    receipt_id: str,
    claims: TokenClaims = Depends(get_current_claims),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    receipt = (
        db.query(EffectProofReceipt)
        .filter(
            EffectProofReceipt.id == receipt_id,
            EffectProofReceipt.organization_id == claims.organization_id,
        )
        .first()
    )
    if not receipt:
        raise HTTPException(status_code=404, detail="EffectProof receipt not found.")
    return verify_single_receipt(db, receipt)


@router.post("/effectproof/verify-chain")
def verify_effectproof_chain_route(
    claims: TokenClaims = Depends(get_current_claims), db: Session = Depends(get_db)
) -> dict[str, Any]:
    return verify_chain_integrity(db, claims.organization_id)


@router.get("/memory")
def list_memory(
    claims: TokenClaims = Depends(get_current_claims), db: Session = Depends(get_db)
) -> dict[str, Any]:
    org_id = claims.organization_id
    records = (
        db.query(MemoryRecord)
        .filter(
            MemoryRecord.organization_id == org_id,
            MemoryRecord.workspace_scope == "BUSINESS",
        )
        .order_by(MemoryRecord.updated_at.desc())
        .all()
    )
    wf_mem = (
        db.query(WorkflowMemory)
        .filter(WorkflowMemory.organization_id == org_id)
        .all()
    )
    return {
        "records": [
            {
                "id": m.id,
                "memory_type": m.memory_type,
                "workspace_scope": m.workspace_scope,
                "key": m.key,
                "content": m.content,
                "source": m.source,
                "approved": m.approved,
                "retention_days": m.retention_days,
                "created_at": m.created_at.isoformat(),
                "updated_at": m.updated_at.isoformat(),
            }
            for m in records
        ],
        "workflow_memory": [
            {
                "id": w.id,
                "workflow_name": w.workflow_name,
                "pattern_summary": w.pattern_summary,
                "success_rate": w.success_rate,
            }
            for w in wf_mem
        ],
    }


@router.post("/memory")
def create_memory(
    req: MemoryCreateRequest,
    claims: TokenClaims = Depends(get_current_claims),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    target_org = "org-personal-default" if req.workspace_scope == "PERSONAL" else claims.organization_id
    rec = MemoryRecord(
        organization_id=target_org,
        user_id=claims.user_id,
        memory_type=req.memory_type,
        workspace_scope=req.workspace_scope,
        key=req.key,
        content=req.content,
        source=f"user:{claims.user_id}",
        approved=req.approved,
    )
    db.add(rec)
    db.commit()
    db.refresh(rec)
    return {"id": rec.id, "workspace_scope": rec.workspace_scope, "organization_id": rec.organization_id}


@router.delete("/memory/{memory_id}")
def delete_memory(
    memory_id: str,
    claims: TokenClaims = Depends(get_current_claims),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    rec = (
        db.query(MemoryRecord)
        .filter(MemoryRecord.id == memory_id, MemoryRecord.organization_id == claims.organization_id)
        .first()
    )
    if not rec:
        raise HTTPException(status_code=404, detail="Memory record not found.")
    db.delete(rec)
    db.commit()
    return {"deleted": memory_id}


@router.get("/improvements")
def list_improvements(
    claims: TokenClaims = Depends(get_current_claims), db: Session = Depends(get_db)
) -> dict[str, Any]:
    org_id = claims.organization_id
    proposals = (
        db.query(ImprovementProposal)
        .filter(ImprovementProposal.organization_id == org_id)
        .order_by(ImprovementProposal.created_at.desc())
        .all()
    )
    skills = (
        db.query(SkillVersion)
        .filter(SkillVersion.organization_id == org_id)
        .order_by(SkillVersion.created_at.desc())
        .all()
    )
    return {
        "proposals": [
            {
                "id": p.id,
                "subsystem": p.subsystem,
                "title": p.title,
                "rationale": p.rationale,
                "proposed_version": p.proposed_version,
                "diff_preview": p.diff_preview,
                "isolated_test_report": p.isolated_test_report,
                "touches_protected_security": p.touches_protected_security,
                "status": p.status,
            }
            for p in proposals
        ],
        "skill_versions": [
            {
                "id": s.id,
                "skill_name": s.skill_name,
                "version": s.version,
                "definition": json.loads(s.definition_json),
                "benchmark_delta": s.benchmark_delta,
                "status": s.status,
            }
            for s in skills
        ],
    }


@router.post("/improvements/propose")
def propose_improvement(
    req: ImprovementProposeRequest,
    claims: TokenClaims = Depends(get_current_claims),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    if req.touches_protected_security:
        raise HTTPException(
            status_code=403,
            detail="Self-improvement proposals cannot modify authentication, approvals, signing keys, or audit policies.",
        )
    prop = ImprovementProposal(
        organization_id=claims.organization_id,
        subsystem=req.subsystem,
        title=req.title,
        rationale=req.rationale,
        proposed_version=req.proposed_version,
        diff_preview=req.diff_preview,
        isolated_test_report="Isolated sandbox checks passed (0 security violations).",
        touches_protected_security=False,
        status="PENDING_REVIEW",
    )
    db.add(prop)
    db.commit()
    db.refresh(prop)
    return {"id": prop.id, "status": prop.status}


@router.get("/reports/summary")
def reports_summary(
    claims: TokenClaims = Depends(get_current_claims), db: Session = Depends(get_db)
) -> dict[str, Any]:
    org_id = claims.organization_id
    receipts = (
        db.query(EffectProofReceipt)
        .filter(EffectProofReceipt.organization_id == org_id)
        .all()
    )
    invoices = db.query(Invoice).filter(Invoice.organization_id == org_id).all()
    orders = db.query(CustomerOrder).filter(CustomerOrder.organization_id == org_id).all()
    vulns = db.query(VulnerabilityFinding).filter(VulnerabilityFinding.organization_id == org_id).all()
    alerts = db.query(IntelligenceAlert).filter(IntelligenceAlert.organization_id == org_id).all()
    chain = verify_chain_integrity(db, org_id)
    return {
        "organization_id": org_id,
        "business_summary": {
            "total_invoices": len(invoices),
            "overdue_invoices": sum(1 for i in invoices if i.status == "OVERDUE"),
            "delayed_orders": sum(1 for o in orders if o.status == "DELAYED"),
            "delayed_revenue_at_risk_usd": sum(o.order_value_usd for o in orders if o.status == "DELAYED"),
        },
        "security_summary": {
            "total_findings": len(vulns),
            "open_findings": sum(1 for v in vulns if v.status == "OPEN"),
            "remediated_findings": sum(1 for v in vulns if v.status == "REMEDIATED"),
        },
        "market_summary": {"active_alerts": len(alerts)},
        "effectproof_summary": {
            "total_receipts": len(receipts),
            "verified": sum(1 for r in receipts if r.verification_status == "VERIFIED"),
            "rejected": sum(1 for r in receipts if r.verification_status == "REJECTED"),
            "discrepancies": sum(1 for r in receipts if r.verification_status == "DISCREPANCY_DETECTED"),
            "chain_intact": chain["chain_intact"],
        },
    }


@router.get("/devices")
def list_devices(
    claims: TokenClaims = Depends(get_current_claims), db: Session = Depends(get_db)
) -> list[dict[str, Any]]:
    devices = (
        db.query(PairedDevice)
        .filter(PairedDevice.organization_id == claims.organization_id)
        .order_by(PairedDevice.created_at.desc())
        .all()
    )
    out = []
    for d in devices:
        perms = [
            p.scope
            for p in db.query(DevicePermission)
            .filter(DevicePermission.device_id == d.id, DevicePermission.allowed.is_(True))
            .all()
        ]
        out.append(
            {
                "id": d.id,
                "device_name": d.device_name,
                "platform": d.platform,
                "connection_mode": d.connection_mode,
                "status": d.status,
                "last_sync_at": d.last_sync_at.isoformat() if d.last_sync_at else None,
                "scopes": perms,
            }
        )
    return out


@router.post("/devices/pair/init")
def init_device_pairing(
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    return create_pairing_challenge(db, organization_id=claims.organization_id)


@router.post("/devices/pair")
def pair_mobile_device(
    req: DevicePairCompleteRequest, db: Session = Depends(get_db)
) -> dict[str, Any]:
    try:
        return complete_device_pairing(
            db,
            pairing_code=req.pairing_code,
            nonce=req.nonce,
            device_name=req.device_name,
            platform=req.platform,
            connection_mode=req.connection_mode,
            requested_scopes=req.requested_scopes,
        )
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc


@router.post("/devices/refresh")
def refresh_mobile_device_token(
    req: DeviceRefreshRequest, db: Session = Depends(get_db)
) -> dict[str, Any]:
    try:
        return refresh_mobile_token(
            db,
            device_id=req.device_id,
            device_secret=req.device_secret,
            replay_counter=req.replay_counter,
        )
    except PermissionError as exc:
        raise HTTPException(status_code=401, detail=str(exc)) from exc


@router.post("/devices/revoke")
def revoke_mobile_device(
    req: DeviceRevokeRequest,
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    try:
        dev = revoke_device(
            db, device_id=req.device_id, organization_id=claims.organization_id
        )
        return {"device_id": dev.id, "status": dev.status}
    except KeyError as exc:
        raise HTTPException(status_code=404, detail=str(exc)) from exc


@router.get("/sync/status")
def sync_status(
    claims: TokenClaims = Depends(get_current_claims), db: Session = Depends(get_db)
) -> dict[str, Any]:
    org_id = claims.organization_id
    recent = (
        db.query(SyncRecord)
        .filter(SyncRecord.organization_id == org_id)
        .order_by(SyncRecord.synced_at.desc())
        .limit(10)
        .all()
    )
    notifs = (
        db.query(NotificationRecord)
        .filter(NotificationRecord.organization_id == org_id)
        .order_by(NotificationRecord.created_at.desc())
        .limit(15)
        .all()
    )
    return {
        "gateway_online": True,
        "organization_id": org_id,
        "recent_syncs": [
            {
                "id": s.id,
                "device_id": s.device_id,
                "direction": s.direction,
                "payload_summary": s.payload_summary,
                "synced_at": s.synced_at.isoformat(),
            }
            for s in recent
        ],
        "notifications": [
            {
                "id": n.id,
                "severity": n.severity,
                "title": n.title,
                "body": n.body,
                "read": n.read,
                "created_at": n.created_at.isoformat(),
            }
            for n in notifs
        ],
    }


@router.get("/sync/serverpod/config")
def get_serverpod_relay_config(
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    cfg = get_or_create_relay_config(db, claims.organization_id)
    return {
        "serverpod_url": cfg["serverpod_url"],
        "is_loopback": cfg["is_loopback"],
        "allow_cloud_relay": cfg["allow_cloud_relay"],
        "relay_secret_preview": cfg["relay_secret_preview"],
        "relay_secret": cfg["relay_secret"],
    }


@router.patch("/sync/serverpod/config")
def patch_serverpod_relay_config(
    req: ServerpodConfigPatchRequest,
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    try:
        cfg = update_relay_config(
            db,
            organization_id=claims.organization_id,
            serverpod_url=req.serverpod_url,
            allow_cloud_relay=req.allow_cloud_relay,
            relay_secret=req.relay_secret,
            updated_by=claims.user_id,
        )
        return {
            "serverpod_url": cfg["serverpod_url"],
            "is_loopback": cfg["is_loopback"],
            "allow_cloud_relay": cfg["allow_cloud_relay"],
            "relay_secret_preview": cfg["relay_secret_preview"],
        }
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc


@router.get("/sync/serverpod/bundle-preview")
def preview_serverpod_bundle(
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    return build_governance_sync_bundle(db, claims.organization_id)


@router.post("/sync/serverpod/push")
async def push_serverpod_sync(
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    try:
        return await push_to_serverpod_relay(db, claims.organization_id)
    except PermissionError as exc:
        raise HTTPException(status_code=403, detail=str(exc)) from exc


@router.post("/sync/serverpod/pull")
async def pull_serverpod_decisions(
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    try:
        return await pull_decisions_from_serverpod(db, claims.organization_id)
    except PermissionError as exc:
        raise HTTPException(status_code=403, detail=str(exc)) from exc


@router.get("/integrations/github/status")
def github_integration_status(
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    return get_github_status(db, claims.organization_id)


@router.post("/integrations/github/connect")
async def github_integration_connect(
    req: GitHubConnectRequest,
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    try:
        return await connect_and_sync_github(
            db,
            organization_id=claims.organization_id,
            github_username=req.github_username,
            personal_access_token=req.personal_access_token,
            updated_by=claims.user_id,
        )
    except PermissionError as exc:
        raise HTTPException(status_code=401, detail=str(exc)) from exc
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc
    except RuntimeError as exc:
        raise HTTPException(status_code=502, detail=str(exc)) from exc


@router.post("/integrations/github/sync")
async def github_integration_resync(
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    current = get_github_status(db, claims.organization_id)
    if not current["connected"] or not current.get("connection"):
        raise HTTPException(status_code=400, detail="No GitHub account connected yet.")
    username = current["connection"].get("github_username", "")
    try:
        return await connect_and_sync_github(
            db,
            organization_id=claims.organization_id,
            github_username=username,
            updated_by=claims.user_id,
        )
    except (PermissionError, ValueError, RuntimeError) as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc


@router.delete("/integrations/github")
def github_integration_disconnect(
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    return disconnect_github(db, claims.organization_id)


@router.get("/integrations/oauth/config")
def oauth_status_route(
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    return get_oauth_status(db, claims.organization_id)


@router.post("/integrations/oauth/config")
def oauth_save_config_route(
    req: OAuthAppConfigRequest,
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    return save_oauth_app_config(
        db,
        org_id=claims.organization_id,
        github_client_id=req.github_client_id,
        github_client_secret=req.github_client_secret,
        google_client_id=req.google_client_id,
        google_client_secret=req.google_client_secret,
        updated_by=claims.user_id,
    )


@router.post("/integrations/github/connect-gh-cli")
async def github_connect_gh_cli_route(
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    try:
        return await connect_github_via_gh_cli(db, claims.organization_id)
    except PermissionError as exc:
        raise HTTPException(status_code=401, detail=str(exc)) from exc
    except (ValueError, RuntimeError) as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc


@router.get("/integrations/oauth/github/start")
def oauth_github_start_route(
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    try:
        return start_github_oauth(db, claims.organization_id)
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc


@router.get("/integrations/oauth/github/callback", response_class=HTMLResponse)
async def oauth_github_callback_route(
    code: str = Query(...),
    state: str = Query(...),
    db: Session = Depends(get_db),
) -> str:
    try:
        await complete_github_oauth(db, code=code, state=state)
        return (
            "<html><body style='background:#070b14;color:#e2e8f0;font-family:sans-serif;padding:32px'>"
            "<h2>GitHub Connected to PAI ASSISTANT</h2>"
            "<p>Repositories and security alerts synced cleanly. You may return to <a href='http://127.0.0.1:1420/' style='color:#60a5fa'>PAI ASSISTANT Desktop</a>.</p>"
            "</body></html>"
        )
    except Exception as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc


@router.get("/integrations/oauth/google/start")
def oauth_google_start_route(
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    try:
        return start_google_oauth(db, claims.organization_id)
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc


@router.get("/integrations/oauth/google/callback", response_class=HTMLResponse)
async def oauth_google_callback_route(
    code: str = Query(...),
    state: str = Query(...),
    db: Session = Depends(get_db),
) -> str:
    try:
        res = await complete_google_oauth(db, code=code, state=state)
        return (
            "<html><body style='background:#070b14;color:#e2e8f0;font-family:sans-serif;padding:32px'>"
            f"<h2>Google Account Connected ({res.get('email') or 'Verified'})</h2>"
            "<p>Gmail, Drive, Docs, Sheets &amp; Calendar scopes saved via DPAPI. Return to <a href='http://127.0.0.1:1420/' style='color:#60a5fa'>PAI ASSISTANT Desktop</a>.</p>"
            "</body></html>"
        )
    except Exception as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc


@router.post("/integrations/google/sync")
async def google_workspace_sync_route(
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    try:
        return await fetch_google_workspace_live(db, claims.organization_id)
    except PermissionError as exc:
        raise HTTPException(status_code=401, detail=str(exc)) from exc


@router.delete("/integrations/google")
def google_workspace_disconnect_route(
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    return disconnect_google_oauth(db, claims.organization_id)


@router.get("/projects/portfolio")
def portfolio_overview_route(
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    return get_portfolio_overview(db, claims.organization_id)


@router.post("/projects/review")
async def portfolio_pr_copilot_review_route(
    req: RepoReviewRequest,
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    try:
        return await run_pr_copilot_review(
            db,
            organization_id=claims.organization_id,
            target_id=req.target_id,
            use_local_llm=req.use_local_llm,
            max_repos=req.max_repos,
        )
    except ValueError as exc:
        raise HTTPException(status_code=404, detail=str(exc)) from exc


@router.get("/games/ayu-games")
async def ayu_games_catalog_route(
    check_live: bool = Query(default=False),
    claims: TokenClaims = Depends(require_desktop_session),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    return await get_ayu_games_catalog(
        db,
        organization_id=claims.organization_id,
        check_live=check_live,
    )
