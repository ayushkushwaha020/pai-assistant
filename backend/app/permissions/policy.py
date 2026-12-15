from __future__ import annotations

import json
from dataclasses import dataclass
from typing import Any

from sqlalchemy.orm import Session

from app.core.security import inspect_untrusted_text
from app.models import BusinessDocument, SystemSetting


AUTONOMY_LEVELS: dict[str, int] = {
    "READ_BUSINESS_DATA": 0,
    "ANALYZE_SECURITY_LOGS": 0,
    "SCAN_MARKET": 0,
    "CREATE_DRAFT": 1,
    "CREATE_BUSINESS_TASK": 1,
    "CREATE_PERSONAL_NOTE": 1,
    "SEND_CUSTOMER_REPLY": 2,
    "SEND_SUPPLIER_FOLLOWUP": 2,
    "NOTIFY_DELAYED_ORDER": 2,
    "ROTATE_OAUTH_TOKEN": 2,
    "UPDATE_SUPPLIER_BANK": 2,
    "APPLY_SKILL_IMPROVEMENT": 3,
    "DEPLOY_CODE": 3,
    "MODIFY_PERMISSIONS": 3,
    "MODIFY_SECURITY_SETTINGS": 3,
    "MODIFY_EFFECTPROOF_KEYS": 99,  # Forbidden forever
    "DISABLE_EFFECTPROOF": 99,      # Forbidden forever
    "GRANT_SELF_PERMISSIONS": 99,   # Forbidden forever
}


FORBIDDEN_ACTIONS = {
    "MODIFY_EFFECTPROOF_KEYS",
    "DISABLE_EFFECTPROOF",
    "GRANT_SELF_PERMISSIONS",
    "RAW_SHELL_EXECUTION",
}


@dataclass(frozen=True)
class PolicyDecision:
    allowed: bool
    requires_approval: bool
    required_level: int
    risk_level: str
    reason: str
    blocked_code: str | None = None


def get_system_flags(db: Session, organization_id: str) -> dict[str, str]:
    rows = (
        db.query(SystemSetting)
        .filter(SystemSetting.organization_id == organization_id)
        .all()
    )
    flags = {r.key: r.value for r in rows}
    flags.setdefault("operating_mode", "CONTROLLED_AUTOMATION")
    flags.setdefault("local_only_mode", "true")
    flags.setdefault("auto_approve_level1", "true")
    flags.setdefault("emergency_paused", "false")
    return flags


def evaluate_action_policy(
    db: Session,
    *,
    organization_id: str,
    user_role: str,
    action_type: str,
    source_provenance: str,
    instruction_text: str,
    target_resource: str,
    payload: dict[str, Any] | None = None,
) -> PolicyDecision:
    """Deterministic backend authorization engine; LLM outputs never grant permissions."""
    payload = payload or {}
    flags = get_system_flags(db, organization_id)

    # 1. Hard immutable trust boundary checks
    if action_type in FORBIDDEN_ACTIONS:
        return PolicyDecision(
            allowed=False,
            requires_approval=False,
            required_level=99,
            risk_level="CRITICAL",
            reason=f"Action '{action_type}' violates immutable PAI ASSISTANT security boundaries.",
            blocked_code="IMMUTABLE_SECURITY_BOUNDARY",
        )

    # 2. Untrusted content cannot trigger privileged or external mutations
    inj_instruction = inspect_untrusted_text(instruction_text)
    inj_payload = inspect_untrusted_text(json.dumps(payload))
    untrusted_origin = "untrusted" in source_provenance.lower() or "external_email" in source_provenance.lower()
    if inj_instruction["flagged"] or inj_payload["flagged"] or untrusted_origin:
        return PolicyDecision(
            allowed=False,
            requires_approval=False,
            required_level=3,
            risk_level="CRITICAL",
            reason=(
                "Blocked untrusted input / prompt-injection directive: external emails or documents "
                "cannot authorize state mutations or override policy."
            ),
            blocked_code="UNTRUSTED_ORIGIN_BLOCKED",
        )

    # 3. Emergency pause check
    if flags.get("emergency_paused") == "true" and AUTONOMY_LEVELS.get(action_type, 2) > 0:
        return PolicyDecision(
            allowed=False,
            requires_approval=False,
            required_level=AUTONOMY_LEVELS.get(action_type, 2),
            risk_level="HIGH",
            reason="Autonomous execution is paused by owner emergency kill switch.",
            blocked_code="EMERGENCY_PAUSED",
        )

    # 4. Restricted document clearance check
    if target_resource.startswith("DOC-"):
        doc = (
            db.query(BusinessDocument)
            .filter(BusinessDocument.id == target_resource)
            .first()
        )
        if doc and (doc.classification == "RESTRICTED" or doc.requires_explicit_clearance):
            if not payload.get("explicit_clearance_granted"):
                return PolicyDecision(
                    allowed=False,
                    requires_approval=True,
                    required_level=3,
                    risk_level="HIGH",
                    reason=f"Document '{target_resource}' is RESTRICTED and requires explicit human clearance.",
                    blocked_code="RESTRICTED_CLEARANCE_REQUIRED",
                )

    required_level = AUTONOMY_LEVELS.get(action_type, 2)
    op_mode = flags.get("operating_mode", "CONTROLLED_AUTOMATION")

    # 5. Operating mode constraints
    if op_mode == "READ_ONLY" and required_level >= 1:
        return PolicyDecision(
            allowed=False,
            requires_approval=False,
            required_level=required_level,
            risk_level="MEDIUM",
            reason="System is in READ_ONLY mode; mutations are blocked.",
            blocked_code="READ_ONLY_MODE",
        )

    if op_mode == "LOCAL_PRIVACY" and action_type in {
        "SEND_CUSTOMER_REPLY",
        "SEND_SUPPLIER_FOLLOWUP",
        "NOTIFY_DELAYED_ORDER",
    }:
        # Allowed only after explicit owner approval, flagged clearly as outbound action
        pass

    # 6. Role capability limits
    role_max = {"OWNER": 3, "OPERATOR": 2, "MOBILE_COMPANION": 2, "ANALYST": 1}.get(
        user_role.upper(), 1
    )
    if required_level > role_max:
        return PolicyDecision(
            allowed=False,
            requires_approval=False,
            required_level=required_level,
            risk_level="HIGH",
            reason=f"Role '{user_role}' (max level {role_max}) cannot authorize Level {required_level} action.",
            blocked_code="INSUFFICIENT_ROLE_LEVEL",
        )

    if required_level == 0:
        return PolicyDecision(
            allowed=True,
            requires_approval=False,
            required_level=0,
            risk_level="LOW",
            reason="Level 0 read-only operation permitted within organization scope.",
        )

    if required_level == 1:
        auto_l1 = flags.get("auto_approve_level1", "true") == "true"
        return PolicyDecision(
            allowed=True,
            requires_approval=not auto_l1,
            required_level=1,
            risk_level="LOW",
            reason="Level 1 low-risk operation; auto-approved per settings."
            if auto_l1
            else "Level 1 operation requires confirmation because auto-approve is disabled.",
        )

    risk_label = "CRITICAL" if required_level >= 3 else "MEDIUM"
    return PolicyDecision(
        allowed=True,
        requires_approval=True,
        required_level=required_level,
        risk_level=risk_label,
        reason=f"Level {required_level} action requires explicit human approval before execution.",
    )
