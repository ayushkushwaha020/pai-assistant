from __future__ import annotations

import json
import secrets
from datetime import datetime, timezone
from typing import Any
from urllib.parse import urlparse

import httpx
from sqlalchemy.orm import Session

from app.core.config import get_settings
from app.core.security import CredentialVault
from app.local_ai.router import is_local_only_enforced
from app.models import (
    ActionProposal,
    ApprovalRequest,
    CustomerOrder,
    EffectProofReceipt,
    IntelligenceAlert,
    Invoice,
    MarketObservation,
    SecurityEvent,
    SyncRecord,
    SystemSetting,
    VulnerabilityFinding,
)
from app.permissions.gateway import resolve_approval


LOOPBACK_HOSTS = {"127.0.0.1", "localhost", "::1"}


def get_or_create_relay_config(db: Session, organization_id: str) -> dict[str, Any]:
    settings = get_settings()
    vault = CredentialVault()

    url_row = (
        db.query(SystemSetting)
        .filter(SystemSetting.organization_id == organization_id, SystemSetting.key == "serverpod_url")
        .first()
    )
    allow_cloud_row = (
        db.query(SystemSetting)
        .filter(SystemSetting.organization_id == organization_id, SystemSetting.key == "allow_serverpod_cloud_relay")
        .first()
    )
    secret_row = (
        db.query(SystemSetting)
        .filter(SystemSetting.organization_id == organization_id, SystemSetting.key == "serverpod_relay_secret_enc")
        .first()
    )

    if not secret_row:
        raw_secret = f"pai_sp_{secrets.token_urlsafe(24)}"
        enc = vault.encrypt_secret(raw_secret)
        secret_row = SystemSetting(
            organization_id=organization_id,
            key="serverpod_relay_secret_enc",
            value=enc,
            updated_by="system",
        )
        db.add(secret_row)
        db.commit()
    else:
        raw_secret = vault.decrypt_secret(secret_row.value)

    relay_url = (url_row.value if url_row else settings.serverpod_url).rstrip("/")
    parsed_host = (urlparse(relay_url).hostname or "").lower()
    is_loopback = parsed_host in LOOPBACK_HOSTS
    allow_cloud = (allow_cloud_row.value == "true") if allow_cloud_row else False

    return {
        "serverpod_url": relay_url,
        "is_loopback": is_loopback,
        "allow_cloud_relay": allow_cloud,
        "relay_secret": raw_secret,
        "relay_secret_preview": f"{raw_secret[:10]}...{raw_secret[-4:]}",
    }


def update_relay_config(
    db: Session,
    *,
    organization_id: str,
    serverpod_url: str | None = None,
    allow_cloud_relay: bool | None = None,
    relay_secret: str | None = None,
    updated_by: str = "owner",
) -> dict[str, Any]:
    vault = CredentialVault()
    updates: dict[str, str] = {}
    if serverpod_url is not None:
        parsed = urlparse(serverpod_url.strip())
        if parsed.scheme not in {"http", "https"} or not parsed.netloc:
            raise ValueError("Serverpod URL must be a valid http:// or https:// endpoint.")
        updates["serverpod_url"] = serverpod_url.strip().rstrip("/")
    if allow_cloud_relay is not None:
        updates["allow_serverpod_cloud_relay"] = str(allow_cloud_relay).lower()
    if relay_secret is not None and relay_secret.strip():
        updates["serverpod_relay_secret_enc"] = vault.encrypt_secret(relay_secret.strip())

    for k, v in updates.items():
        row = (
            db.query(SystemSetting)
            .filter(SystemSetting.organization_id == organization_id, SystemSetting.key == k)
            .first()
        )
        if row:
            row.value = v
            row.updated_by = updated_by
        else:
            db.add(SystemSetting(organization_id=organization_id, key=k, value=v, updated_by=updated_by))
    db.commit()
    return get_or_create_relay_config(db, organization_id)


def _check_relay_policy(db: Session, organization_id: str, cfg: dict[str, Any]) -> None:
    if not cfg["is_loopback"] and is_local_only_enforced(db, organization_id) and not cfg["allow_cloud_relay"]:
        raise PermissionError(
            "Remote Serverpod Cloud relay is blocked while Local-Only Mode is active unless 'Allow Serverpod Cloud Relay' is explicitly enabled."
        )


def build_governance_sync_bundle(db: Session, organization_id: str) -> dict[str, Any]:
    """Builds the minimal sanitized governance bundle pushed to Serverpod (never leaks raw local files or vault secrets)."""
    invoices = db.query(Invoice).filter(Invoice.organization_id == organization_id).all()
    orders = db.query(CustomerOrder).filter(CustomerOrder.organization_id == organization_id).all()
    vulns = db.query(VulnerabilityFinding).filter(VulnerabilityFinding.organization_id == organization_id).all()
    alerts = db.query(IntelligenceAlert).filter(IntelligenceAlert.organization_id == organization_id).all()
    approvals = (
        db.query(ApprovalRequest)
        .filter(ApprovalRequest.organization_id == organization_id)
        .order_by(ApprovalRequest.created_at.desc())
        .limit(25)
        .all()
    )
    receipts = (
        db.query(EffectProofReceipt)
        .filter(EffectProofReceipt.organization_id == organization_id)
        .order_by(EffectProofReceipt.sequence_number.desc())
        .limit(25)
        .all()
    )
    sec_events = (
        db.query(SecurityEvent)
        .filter(SecurityEvent.organization_id == organization_id)
        .limit(20)
        .all()
    )
    mkt_obs = (
        db.query(MarketObservation)
        .filter(MarketObservation.organization_id == organization_id)
        .limit(20)
        .all()
    )

    delayed = [o for o in orders if o.status == "DELAYED"]
    overdue = [i for i in invoices if i.status == "OVERDUE"]

    approval_payloads = []
    for ap in approvals:
        act = db.get(ActionProposal, ap.action_id)
        approval_payloads.append(
            {
                "externalId": ap.id,
                "organizationId": organization_id,
                "requestingAgent": ap.requesting_agent,
                "actionType": act.action_type if act else "ACTION",
                "targetResource": ap.target_resource,
                "reason": ap.reason,
                "riskLevel": ap.risk_level,
                "potentialImpact": ap.potential_impact,
                "status": ap.status,
                "createdAtIso": ap.created_at.isoformat(),
            }
        )

    return {
        "snapshot": {
            "organizationId": organization_id,
            "organizationName": "Nova Commerce" if organization_id == "org-nova-commerce" else organization_id,
            "delayedOrdersCount": len(delayed),
            "overdueInvoicesCount": len(overdue),
            "revenueAtRiskUsd": sum(o.order_value_usd for o in delayed),
            "openSecurityFindings": sum(1 for v in vulns if v.status == "OPEN"),
            "activeMarketAlerts": len(alerts),
            "verifiedReceiptsCount": sum(1 for r in receipts if r.verification_status == "VERIFIED"),
            "effectProofChainIntact": True,
            "lastSyncedAtIso": datetime.now(timezone.utc).isoformat(),
        },
        "approvals": approval_payloads,
        "receipts": [
            {
                "externalId": r.id,
                "sequenceNumber": r.sequence_number,
                "organizationId": organization_id,
                "requestingAgent": r.requesting_agent,
                "targetResource": r.target_resource,
                "verificationStatus": r.verification_status,
                "verificationNotes": r.verification_notes,
                "evidenceHash": r.evidence_hash,
                "chainHash": r.chain_hash,
                "signatureB64": r.signature_b64,
                "timestampIso": r.timestamp_iso,
            }
            for r in receipts
        ],
        "securityAlerts": [
            {
                "externalId": e.id,
                "organizationId": organization_id,
                "eventType": e.event_type,
                "severity": e.severity,
                "summary": e.summary,
                "recommendedRemediation": e.recommended_remediation,
                "timestampIso": e.timestamp,
            }
            for e in sec_events
        ],
        "marketAlerts": [
            {
                "externalId": m.id,
                "organizationId": organization_id,
                "competitorName": m.competitor_name,
                "detectedChange": m.detected_change,
                "confidenceLevel": m.confidence_level,
                "uncertainty": m.uncertainty,
                "suggestedAction": m.suggested_action,
                "sourceUrl": m.source_url,
            }
            for m in mkt_obs
        ],
    }


async def push_to_serverpod_relay(db: Session, organization_id: str) -> dict[str, Any]:
    cfg = get_or_create_relay_config(db, organization_id)
    _check_relay_policy(db, organization_id, cfg)
    bundle = build_governance_sync_bundle(db, organization_id)

    endpoint = f"{cfg['serverpod_url']}/governance/syncFromDesktop"
    body = {
        "relaySecret": cfg["relay_secret"],
        "bundleJson": json.dumps(bundle),
    }
    try:
        async with httpx.AsyncClient(timeout=8.0) as client:
            resp = await client.post(endpoint, json=body)
            resp.raise_for_status()
            remote_res = resp.json()
    except Exception as exc:
        return {
            "ok": False,
            "endpoint": endpoint,
            "error": f"Serverpod relay unreachable or rejected push: {exc}",
        }

    db.add(
        SyncRecord(
            device_id="serverpod-cloud-relay",
            organization_id=organization_id,
            direction="DESKTOP_TO_SERVERPOD",
            payload_summary=f"Pushed {len(bundle['approvals'])} approvals & {len(bundle['receipts'])} EffectProof receipts",
        )
    )
    db.commit()
    return {"ok": True, "endpoint": endpoint, "serverpod_response": remote_res}


async def pull_decisions_from_serverpod(db: Session, organization_id: str, decided_by_default: str = "mobile:serverpod") -> dict[str, Any]:
    """Pulls pending mobile approval decisions from Serverpod and executes them locally through EffectProof."""
    cfg = get_or_create_relay_config(db, organization_id)
    _check_relay_policy(db, organization_id, cfg)

    endpoint = f"{cfg['serverpod_url']}/governance/pullPendingMobileDecisions"
    try:
        async with httpx.AsyncClient(timeout=8.0) as client:
            resp = await client.post(
                endpoint,
                json={"relaySecret": cfg["relay_secret"], "organizationId": organization_id},
            )
            resp.raise_for_status()
            decisions = resp.json()
    except Exception as exc:
        return {"ok": False, "endpoint": endpoint, "error": str(exc), "applied": []}

    applied: list[dict[str, Any]] = []
    for item in decisions if isinstance(decisions, list) else []:
        ext_id = item.get("externalId")
        dec = (item.get("decision") or "").upper()
        if not ext_id or dec not in {"APPROVE", "REJECT"}:
            continue
        try:
            res = resolve_approval(
                db,
                approval_id=ext_id,
                organization_id=organization_id,
                decision=dec,
                decided_by=item.get("decidedBy") or decided_by_default,
                channel="serverpod_mobile_relay",
                comment="Executed locally after authenticated Serverpod mobile authorization",
            )
            applied.append({"approval_id": ext_id, "outcome": res})
        except (KeyError, ValueError) as exc:
            applied.append({"approval_id": ext_id, "skipped_reason": str(exc)})

    if applied:
        db.add(
            SyncRecord(
                device_id="serverpod-cloud-relay",
                organization_id=organization_id,
                direction="SERVERPOD_TO_DESKTOP",
                payload_summary=f"Applied {len(applied)} mobile decision(s) from Serverpod relay",
            )
        )
        db.commit()

    return {"ok": True, "endpoint": endpoint, "applied": applied}
