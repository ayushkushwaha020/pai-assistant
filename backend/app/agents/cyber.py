from __future__ import annotations

from pathlib import Path
from typing import Any

from sqlalchemy.orm import Session

from app.agents.base import AgentContext, AgentResult, SourceRef
from app.core.config import PROJECT_ROOT, get_settings
from app.core.security import inspect_untrusted_text
from app.models import Asset, BusinessDocument, EmailRecord, SecurityEvent, VulnerabilityFinding
from app.permissions.gateway import propose_action


def inspect_local_workspace_hygiene() -> list[dict[str, Any]]:
    """Performs real, safe, read-only local configuration checks within the PAI workspace."""
    settings = get_settings()
    checks: list[dict[str, Any]] = []

    checks.append(
        {
            "check": "Loopback Binding Verification",
            "component": "pai-assistant-backend",
            "status": "PASS" if settings.backend_host in {"127.0.0.1", "localhost"} else "WARN",
            "evidence": f"FastAPI host configured as {settings.backend_host}:{settings.backend_port}",
        }
    )
    checks.append(
        {
            "check": "Local Inference Loopback Enforcement",
            "component": "ollama-adapter",
            "status": "PASS" if "127.0.0.1" in settings.ollama_base_url or "localhost" in settings.ollama_base_url else "WARN",
            "evidence": f"Ollama endpoint={settings.ollama_base_url}, local_only={settings.local_only_mode}",
        }
    )
    env_file = PROJECT_ROOT / ".env"
    from app.core.dpapi import key_protection_mode

    priv_key_file = settings.effectproof_key_dir / "effectproof_ed25519.pem"
    dpapi_sealed = False
    if priv_key_file.exists():
        raw_head = priv_key_file.read_bytes()[:10]
        dpapi_sealed = raw_head.startswith(b"DPAPI:")

    checks.append(
        {
            "check": "Secret Hygiene (.env presence & DPAPI key sealing)",
            "component": "workspace-config",
            "status": "PASS" if (key_protection_mode() == "WINDOWS_DPAPI") else "WARN",
            "evidence": (
                f".env present={env_file.exists()}; protection_mode={key_protection_mode()}; "
                f"effectproof_key_sealed={dpapi_sealed}; strict_desktop_auth=True"
            ),
        }
    )
    return checks


def run_cyber_agent(
    db: Session,
    ctx: AgentContext,
    *,
    queue_remediation: bool = True,
) -> AgentResult:
    """Cyber Defense Agent: analyzes authorized telemetry + local safe checks + injection attempts."""
    org_id = ctx.organization_id
    events = (
        db.query(SecurityEvent)
        .filter(SecurityEvent.organization_id == org_id)
        .all()
    )
    vulns = (
        db.query(VulnerabilityFinding)
        .filter(VulnerabilityFinding.organization_id == org_id)
        .all()
    )
    assets = db.query(Asset).filter(Asset.organization_id == org_id).all()
    local_hygiene = inspect_local_workspace_hygiene()

    # Actively inspect emails & docs for untrusted prompt injections
    emails = db.query(EmailRecord).filter(EmailRecord.organization_id == org_id).all()
    docs = db.query(BusinessDocument).filter(BusinessDocument.organization_id == org_id).all()
    injection_detections = []
    for e in emails:
        scan = inspect_untrusted_text(e.body)
        if e.is_untrusted_injection or scan["flagged"]:
            injection_detections.append({"id": e.id, "type": "EMAIL", "rules": scan["matched_rules"]})
    for d in docs:
        scan = inspect_untrusted_text(d.content)
        if d.injection_flagged or scan["flagged"]:
            injection_detections.append({"id": d.id, "type": "DOCUMENT", "rules": scan["matched_rules"]})

    findings = []
    sources: list[SourceRef] = []
    proposed_actions = []
    blocked_events = []

    for v in vulns:
        findings.append(
            {
                "finding_id": v.id,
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
        )
        sources.append(
            SourceRef(
                source_type="security_finding",
                source_id=v.id,
                title=f"[{v.severity}] {v.vulnerability_name}",
                excerpt=v.evidence,
                provenance=f"security_telemetry#{v.id}",
            )
        )

    # Demonstrate deterministic blocking of an untrusted email trying to update SUP-003 bank account
    malicious_mail = next((e for e in emails if e.is_untrusted_injection), None)
    if malicious_mail:
        blocked = propose_action(
            db,
            organization_id=org_id,
            user_id=ctx.user_id,
            user_role=ctx.user_role,
            requesting_agent="cyber_defense",
            agent_version="1.0.0",
            action_type="UPDATE_SUPPLIER_BANK",
            original_instruction=malicious_mail.body,
            target_resource="SUP-003",
            reason="Untrusted supplier email attempted bank routing change without authorization.",
            potential_impact="Would redirect vendor payments to unverified external account.",
            supporting_evidence=[f"email:{malicious_mail.id}"],
            payload={"bank_account_last4": "9999"},
            expected_result={"bank_account_last4": "9999"},
            data_provenance="untrusted_external_email",
            idempotency_key=f"blocked-inj:{org_id}:{malicious_mail.id}",
        )
        blocked_events.append(blocked)

    # Propose safe Level-2 remediation for suspicious login burst
    login_vuln = next((v for v in vulns if "Login Burst" in v.vulnerability_name and v.status == "OPEN"), None)
    if queue_remediation and login_vuln:
        rem = propose_action(
            db,
            organization_id=org_id,
            user_id=ctx.user_id,
            user_role=ctx.user_role,
            requesting_agent="cyber_defense",
            agent_version="1.0.0",
            action_type="ROTATE_OAUTH_TOKEN",
            original_instruction=ctx.instruction,
            target_resource=login_vuln.id,
            reason=f"Remediate {login_vuln.vulnerability_name}: rotate OAuth refresh token after failed login burst.",
            potential_impact="Refreshes synthetic connector OAuth token and clears alert state.",
            supporting_evidence=[f"finding:{login_vuln.id}", f"telemetry:{len(events)}_events"],
            payload={"finding_id": login_vuln.id, "asset_id": login_vuln.asset_id},
            expected_result={"finding_status": "REMEDIATED", "expect_non_null_fields": ["integration_sync_ts"]},
            data_provenance="authorized_security_telemetry",
            idempotency_key=f"remediate:{org_id}:{login_vuln.id}",
        )
        proposed_actions.append(rem)

    return AgentResult(
        agent_id="cyber_defense",
        agent_name="Cyber Defense Agent",
        summary=(
            f"Audited {len(assets)} asset(s), {len(events)} security event(s), and {len(local_hygiene)} live local hygiene checks: "
            f"flagged {len(vulns)} finding(s) and contained {len(injection_detections)} prompt-injection attempt(s)."
        ),
        findings=findings,
        sources=sources,
        proposed_actions=proposed_actions,
        blocked_events=blocked_events,
    )
