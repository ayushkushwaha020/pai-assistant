from __future__ import annotations

from typing import Any

from sqlalchemy.orm import Session

from app.database.session import SessionLocal
from app.models import (
    BusinessTask,
    CustomerOrder,
    EmailRecord,
    ImprovementProposal,
    Integration,
    SkillVersion,
    Supplier,
    VulnerabilityFinding,
)


def _read_authoritative_state(
    db: Session,
    organization_id: str,
    action_type: str,
    target_resource: str,
) -> dict[str, Any]:
    """Reads actual resource state from SQLite via an independent query."""
    if action_type == "SEND_CUSTOMER_REPLY":
        email = (
            db.query(EmailRecord)
            .filter(EmailRecord.id == target_resource, EmailRecord.organization_id == organization_id)
            .first()
        )
        if not email:
            return {"exists": False}
        return {
            "exists": True,
            "email_id": email.id,
            "replied": bool(email.replied),
            "has_draft": bool(email.draft_reply),
        }

    if action_type == "SEND_SUPPLIER_FOLLOWUP":
        sup = (
            db.query(Supplier)
            .filter(Supplier.id == target_resource, Supplier.organization_id == organization_id)
            .first()
        )
        if not sup:
            return {"exists": False}
        return {
            "exists": True,
            "supplier_id": sup.id,
            "status": sup.status,
            "last_followup_at": sup.last_followup_at,
        }

    if action_type == "NOTIFY_DELAYED_ORDER":
        order = (
            db.query(CustomerOrder)
            .filter(CustomerOrder.id == target_resource, CustomerOrder.organization_id == organization_id)
            .first()
        )
        if not order:
            return {"exists": False}
        return {
            "exists": True,
            "order_id": order.id,
            "status": order.status,
            "customer_notified": bool(order.customer_notified),
        }

    if action_type == "CREATE_BUSINESS_TASK":
        task = (
            db.query(BusinessTask)
            .filter(
                BusinessTask.organization_id == organization_id,
                BusinessTask.linked_resource == target_resource,
            )
            .order_by(BusinessTask.created_at.desc())
            .first()
        )
        if not task:
            return {"exists": False}
        return {
            "exists": True,
            "task_id": task.id,
            "status": task.status,
            "title": task.title,
        }

    if action_type == "ROTATE_OAUTH_TOKEN":
        finding = (
            db.query(VulnerabilityFinding)
            .filter(
                VulnerabilityFinding.id == target_resource,
                VulnerabilityFinding.organization_id == organization_id,
            )
            .first()
        )
        integ = (
            db.query(Integration)
            .filter(Integration.organization_id == organization_id, Integration.provider == "google_gmail")
            .first()
        )
        return {
            "exists": bool(finding),
            "finding_status": finding.status if finding else None,
            "integration_sync_ts": integ.last_sync_at.isoformat() if (integ and integ.last_sync_at) else None,
        }

    if action_type == "APPLY_SKILL_IMPROVEMENT":
        prop = (
            db.query(ImprovementProposal)
            .filter(
                ImprovementProposal.id == target_resource,
                ImprovementProposal.organization_id == organization_id,
            )
            .first()
        )
        skill = (
            db.query(SkillVersion)
            .filter(
                SkillVersion.organization_id == organization_id,
                SkillVersion.version == (prop.proposed_version if prop else ""),
            )
            .first()
        )
        return {
            "exists": bool(prop),
            "proposal_status": prop.status if prop else None,
            "skill_released": bool(skill),
            "skill_version": skill.version if skill else None,
        }

    if action_type == "UPDATE_SUPPLIER_BANK":
        sup = (
            db.query(Supplier)
            .filter(Supplier.id == target_resource, Supplier.organization_id == organization_id)
            .first()
        )
        if not sup:
            return {"exists": False}
        return {
            "exists": True,
            "supplier_id": sup.id,
            "bank_account_last4": sup.bank_account_last4,
        }

    return {"exists": False, "action_type": action_type}


def capture_before_state(
    organization_id: str, action_type: str, target_resource: str
) -> dict[str, Any]:
    """Opens a fresh read session to capture pre-execution authoritative state."""
    with SessionLocal() as read_db:
        return _read_authoritative_state(read_db, organization_id, action_type, target_resource)


def verify_actual_outcome(
    *,
    organization_id: str,
    action_type: str,
    target_resource: str,
    expected_result: dict[str, Any],
    verification_reachable: bool = True,
) -> tuple[str, dict[str, Any], str]:
    """Independently verifies actual resulting state without trusting agent assertions."""
    if not verification_reachable:
        return (
            "VERIFICATION_UNAVAILABLE",
            {"reachable": False},
            "Independent verification endpoint could not be reached; refusing to mark VERIFIED.",
        )

    with SessionLocal() as read_db:
        actual = _read_authoritative_state(read_db, organization_id, action_type, target_resource)

    if not actual.get("exists", False):
        return (
            "DISCREPANCY_DETECTED",
            actual,
            f"Target resource '{target_resource}' does not exist in authoritative read path.",
        )

    mismatches: list[str] = []
    for key, expected_val in expected_result.items():
        if key == "expect_non_null_fields":
            for field in expected_val:
                if not actual.get(field):
                    mismatches.append(f"Expected non-empty '{field}', got {actual.get(field)!r}")
            continue
        if actual.get(key) != expected_val:
            mismatches.append(
                f"Field '{key}' expected {expected_val!r} but authoritative read returned {actual.get(key)!r}"
            )

    if mismatches:
        return (
            "DISCREPANCY_DETECTED",
            actual,
            "State discrepancy detected: " + "; ".join(mismatches),
        )

    return (
        "VERIFIED",
        actual,
        "Independent read-path state verification matched all expected postconditions.",
    )
