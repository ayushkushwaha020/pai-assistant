from __future__ import annotations

import json
import secrets
from datetime import datetime, timedelta, timezone
from typing import Any

from sqlalchemy.orm import Session

from app.core.security import sha256_hex
from app.effectproof.engine import record_effectproof_receipt
from app.effectproof.verifier import capture_before_state, verify_actual_outcome
from app.models import (
    ActionProposal,
    ApprovalDecision,
    ApprovalRequest,
    BusinessTask,
    CustomerOrder,
    EmailRecord,
    ExecutionEvent,
    ImprovementProposal,
    Integration,
    NotificationRecord,
    SkillVersion,
    Supplier,
    VulnerabilityFinding,
)
from app.permissions.policy import evaluate_action_policy


def propose_action(
    db: Session,
    *,
    organization_id: str,
    user_id: str,
    user_role: str,
    requesting_agent: str,
    agent_version: str,
    action_type: str,
    original_instruction: str,
    target_resource: str,
    reason: str,
    potential_impact: str,
    supporting_evidence: list[str],
    payload: dict[str, Any],
    expected_result: dict[str, Any],
    data_provenance: str = "internal_user_instruction",
    idempotency_key: str | None = None,
    ttl_minutes: int = 60,
) -> dict[str, Any]:
    """Creates an action proposal, evaluates deterministic policy, and queues approval if needed."""
    key = idempotency_key or sha256_hex(
        f"{organization_id}:{action_type}:{target_resource}:{json.dumps(payload, sort_keys=True)}"
    )

    # Deduplicate active/existing idempotent proposals
    existing = (
        db.query(ActionProposal)
        .filter(ActionProposal.idempotency_key == key)
        .first()
    )
    if existing:
        existing_app = (
            db.query(ApprovalRequest)
            .filter(ApprovalRequest.action_id == existing.id)
            .first()
        )
        return {
            "deduplicated": True,
            "action_id": existing.id,
            "approval_id": existing_app.id if existing_app else None,
            "status": existing.status,
            "policy_reason": "Duplicate request detected via idempotency key; returning existing proposal.",
        }

    decision = evaluate_action_policy(
        db,
        organization_id=organization_id,
        user_role=user_role,
        action_type=action_type,
        source_provenance=data_provenance,
        instruction_text=original_instruction,
        target_resource=target_resource,
        payload=payload,
    )

    plan = {
        "action_type": action_type,
        "target_resource": target_resource,
        "payload": payload,
    }
    risk_assessment = {
        "risk_level": decision.risk_level,
        "required_level": decision.required_level,
        "reason": decision.reason,
        "blocked_code": decision.blocked_code,
    }

    action = ActionProposal(
        organization_id=organization_id,
        user_id=user_id,
        requesting_agent=requesting_agent,
        agent_version=agent_version,
        action_type=action_type,
        original_instruction=original_instruction,
        normalized_plan_json=json.dumps(plan),
        target_resource=target_resource,
        required_level=decision.required_level,
        risk_assessment_json=json.dumps(risk_assessment),
        expected_result_json=json.dumps(expected_result),
        idempotency_key=key,
        status="DENIED" if not decision.allowed else ("PENDING_APPROVAL" if decision.requires_approval else "AUTO_APPROVED"),
    )
    db.add(action)
    db.flush()

    if not decision.allowed:
        before = capture_before_state(organization_id, action_type, target_resource)
        receipt = record_effectproof_receipt(
            db,
            action_id=action.id,
            organization_id=organization_id,
            user_id=user_id,
            requesting_agent=requesting_agent,
            agent_version=agent_version,
            original_user_instruction=original_instruction,
            normalized_action_plan=plan,
            input_data_references=supporting_evidence,
            data_provenance=data_provenance,
            target_resource=target_resource,
            permission_requirements={"required_level": decision.required_level, "user_role": user_role},
            risk_assessment=risk_assessment,
            approval_record={"status": "DENIED_BY_POLICY", "reason": decision.reason},
            execution_event={"executed": False, "blocked_code": decision.blocked_code},
            before_state=before,
            expected_result=expected_result,
            actual_result=before,
            verification_status="REJECTED",
            verification_notes=decision.reason,
        )
        return {
            "deduplicated": False,
            "allowed": False,
            "action_id": action.id,
            "approval_id": None,
            "status": "REJECTED",
            "policy_reason": decision.reason,
            "blocked_code": decision.blocked_code,
            "receipt_id": receipt.id,
        }

    if decision.requires_approval:
        approval = ApprovalRequest(
            action_id=action.id,
            organization_id=organization_id,
            requesting_agent=requesting_agent,
            target_resource=target_resource,
            reason=reason,
            risk_level=decision.risk_level,
            potential_impact=potential_impact,
            supporting_evidence_json=json.dumps(supporting_evidence),
            proposed_payload_json=json.dumps(payload),
            status="PENDING",
            nonce=secrets.token_hex(16),
            expires_at=datetime.now(timezone.utc) + timedelta(minutes=ttl_minutes),
        )
        db.add(approval)
        db.commit()
        db.refresh(approval)
        return {
            "deduplicated": False,
            "allowed": True,
            "requires_approval": True,
            "action_id": action.id,
            "approval_id": approval.id,
            "status": "PENDING",
            "policy_reason": decision.reason,
        }

    # Auto-approved Level 0/1 action: execute and verify immediately
    db.commit()
    exec_result = execute_and_verify_action(
        db,
        action=action,
        decided_by="policy:auto_level1",
        channel="desktop_policy",
        supporting_evidence=supporting_evidence,
        data_provenance=data_provenance,
    )
    return {
        "deduplicated": False,
        "allowed": True,
        "requires_approval": False,
        "action_id": action.id,
        "approval_id": None,
        **exec_result,
    }


def _apply_controlled_mutation(
    db: Session,
    *,
    organization_id: str,
    action_type: str,
    target_resource: str,
    payload: dict[str, Any],
) -> dict[str, Any]:
    """Deterministic business system executor; never runs arbitrary shell or LLM code."""
    if payload.get("_simulate_execution_failure"):
        return {"executed": False, "error": "Simulated downstream connector error."}

    if payload.get("_simulate_noop_discrepancy"):
        # Simulates an agent claiming success without changing actual target state
        return {"executed": True, "agent_claimed_success": True, "mutated": False}

    if action_type == "SEND_CUSTOMER_REPLY":
        email = (
            db.query(EmailRecord)
            .filter(EmailRecord.id == target_resource, EmailRecord.organization_id == organization_id)
            .first()
        )
        if not email:
            return {"executed": False, "error": f"Email '{target_resource}' not found."}
        email.draft_reply = payload.get("reply_body", email.draft_reply or "Thank you for contacting Nova Commerce.")
        email.replied = True
        linked_order_id = payload.get("linked_order_id")
        if linked_order_id:
            order = (
                db.query(CustomerOrder)
                .filter(CustomerOrder.id == linked_order_id, CustomerOrder.organization_id == organization_id)
                .first()
            )
            if order:
                order.customer_notified = True
        db.commit()
        return {"executed": True, "email_id": email.id, "replied": True}

    if action_type == "SEND_SUPPLIER_FOLLOWUP":
        sup = (
            db.query(Supplier)
            .filter(Supplier.id == target_resource, Supplier.organization_id == organization_id)
            .first()
        )
        if not sup:
            return {"executed": False, "error": f"Supplier '{target_resource}' not found."}
        now_iso = datetime.now(timezone.utc).isoformat()
        sup.last_followup_at = now_iso
        sup.notes = f"{sup.notes} | Follow-up dispatched {now_iso}: {payload.get('subject', 'Invoice follow-up')}"
        db.add(
            NotificationRecord(
                organization_id=organization_id,
                severity="INFO",
                title=f"Supplier Follow-Up Sent to {sup.name}",
                body=payload.get("message_body", "Remittance & dispatch release request sent."),
            )
        )
        db.commit()
        return {"executed": True, "supplier_id": sup.id, "last_followup_at": now_iso}

    if action_type == "NOTIFY_DELAYED_ORDER":
        order = (
            db.query(CustomerOrder)
            .filter(CustomerOrder.id == target_resource, CustomerOrder.organization_id == organization_id)
            .first()
        )
        if not order:
            return {"executed": False, "error": f"Order '{target_resource}' not found."}
        order.customer_notified = True
        db.commit()
        return {"executed": True, "order_id": order.id, "customer_notified": True}

    if action_type == "CREATE_BUSINESS_TASK":
        task = BusinessTask(
            organization_id=organization_id,
            title=payload.get("title", f"Follow up on {target_resource}"),
            owner_agent=payload.get("owner_agent", "autonomous_operations"),
            priority=payload.get("priority", "HIGH"),
            status="OPEN",
            linked_resource=target_resource,
        )
        db.add(task)
        db.commit()
        return {"executed": True, "task_id": task.id}

    if action_type == "ROTATE_OAUTH_TOKEN":
        finding = (
            db.query(VulnerabilityFinding)
            .filter(VulnerabilityFinding.id == target_resource, VulnerabilityFinding.organization_id == organization_id)
            .first()
        )
        if finding:
            finding.status = "REMEDIATED"
        integ = (
            db.query(Integration)
            .filter(Integration.organization_id == organization_id, Integration.provider == "google_gmail")
            .first()
        )
        if integ:
            integ.last_sync_at = datetime.now(timezone.utc)
        db.commit()
        return {"executed": True, "finding_id": target_resource, "status": "REMEDIATED"}

    if action_type == "APPLY_SKILL_IMPROVEMENT":
        prop = (
            db.query(ImprovementProposal)
            .filter(ImprovementProposal.id == target_resource, ImprovementProposal.organization_id == organization_id)
            .first()
        )
        if not prop:
            return {"executed": False, "error": f"Proposal '{target_resource}' not found."}
        if prop.touches_protected_security:
            return {"executed": False, "error": "Protected security modification denied."}
        prop.status = "APPROVED"
        db.add(
            SkillVersion(
                organization_id=organization_id,
                skill_name="supplier_escalation_skill",
                version=prop.proposed_version,
                definition_json=json.dumps({"sla_threshold_days": 7, "attach_order_impact": True, "auto_draft_customer_eta": True}),
                benchmark_delta="+18% resolution speed (isolated replay)",
                status="ACTIVE",
            )
        )
        db.commit()
        return {"executed": True, "proposal_id": prop.id, "released_version": prop.proposed_version}

    return {"executed": False, "error": f"Unsupported action_type '{action_type}'."}


def execute_and_verify_action(
    db: Session,
    *,
    action: ActionProposal,
    decided_by: str,
    channel: str,
    supporting_evidence: list[str],
    data_provenance: str,
    override_payload: dict[str, Any] | None = None,
    verification_reachable: bool = True,
) -> dict[str, Any]:
    """Captures before-state, executes through controlled gateway, independently verifies, and signs receipt."""
    plan = json.loads(action.normalized_plan_json)
    payload = override_payload if override_payload is not None else plan.get("payload", {})
    plan["payload"] = payload
    expected_result = json.loads(action.expected_result_json)
    risk_assessment = json.loads(action.risk_assessment_json)

    before_state = capture_before_state(
        action.organization_id, action.action_type, action.target_resource
    )
    action.status = "EXECUTING"
    db.add(
        ExecutionEvent(
            action_id=action.id,
            organization_id=action.organization_id,
            stage="BEFORE_STATE_CAPTURED",
            status="EXECUTING",
            detail_json=json.dumps(before_state),
        )
    )
    db.commit()

    exec_event = _apply_controlled_mutation(
        db,
        organization_id=action.organization_id,
        action_type=action.action_type,
        target_resource=action.target_resource,
        payload=payload,
    )

    if not exec_event.get("executed"):
        action.status = "FAILED"
        db.commit()
        receipt = record_effectproof_receipt(
            db,
            action_id=action.id,
            organization_id=action.organization_id,
            user_id=action.user_id,
            requesting_agent=action.requesting_agent,
            agent_version=action.agent_version,
            original_user_instruction=action.original_instruction,
            normalized_action_plan=plan,
            input_data_references=supporting_evidence,
            data_provenance=data_provenance,
            target_resource=action.target_resource,
            permission_requirements={"required_level": action.required_level},
            risk_assessment=risk_assessment,
            approval_record={"decided_by": decided_by, "channel": channel, "status": "APPROVED"},
            execution_event=exec_event,
            before_state=before_state,
            expected_result=expected_result,
            actual_result=before_state,
            verification_status="FAILED",
            verification_notes=exec_event.get("error", "Execution failed."),
        )
        return {
            "status": "FAILED",
            "verification_status": "FAILED",
            "execution_event": exec_event,
            "receipt_id": receipt.id,
        }

    # Independent state verification (never trusts agent assertion)
    ver_status, actual_state, ver_notes = verify_actual_outcome(
        organization_id=action.organization_id,
        action_type=action.action_type,
        target_resource=action.target_resource,
        expected_result=expected_result,
        verification_reachable=verification_reachable,
    )
    action.status = ver_status
    db.add(
        ExecutionEvent(
            action_id=action.id,
            organization_id=action.organization_id,
            stage="INDEPENDENT_VERIFICATION",
            status=ver_status,
            detail_json=json.dumps({"actual": actual_state, "notes": ver_notes}),
        )
    )
    db.commit()

    receipt = record_effectproof_receipt(
        db,
        action_id=action.id,
        organization_id=action.organization_id,
        user_id=action.user_id,
        requesting_agent=action.requesting_agent,
        agent_version=action.agent_version,
        original_user_instruction=action.original_instruction,
        normalized_action_plan=plan,
        input_data_references=supporting_evidence,
        data_provenance=data_provenance,
        target_resource=action.target_resource,
        permission_requirements={"required_level": action.required_level},
        risk_assessment=risk_assessment,
        approval_record={"decided_by": decided_by, "channel": channel, "status": "APPROVED"},
        execution_event=exec_event,
        before_state=before_state,
        expected_result=expected_result,
        actual_result=actual_state,
        verification_status=ver_status,
        verification_notes=ver_notes,
    )

    return {
        "status": ver_status,
        "verification_status": ver_status,
        "verification_notes": ver_notes,
        "before_state": before_state,
        "actual_result": actual_state,
        "receipt_id": receipt.id,
        "receipt_sequence": receipt.sequence_number,
        "chain_hash": receipt.chain_hash,
        "signature_b64": receipt.signature_b64,
    }


def resolve_approval(
    db: Session,
    *,
    approval_id: str,
    organization_id: str,
    decision: str,  # "APPROVE" | "REJECT"
    decided_by: str,
    channel: str = "desktop",
    comment: str = "",
    edited_payload: dict[str, Any] | None = None,
    verification_reachable: bool = True,
) -> dict[str, Any]:
    """Handles human approval or rejection with strict replay & expiry protection."""
    approval = (
        db.query(ApprovalRequest)
        .filter(
            ApprovalRequest.id == approval_id,
            ApprovalRequest.organization_id == organization_id,
        )
        .first()
    )
    if not approval:
        raise KeyError("Approval request not found.")

    if approval.status != "PENDING":
        raise ValueError(
            f"Approval '{approval_id}' already finalized with status '{approval.status}' (replay blocked)."
        )

    now = datetime.now(timezone.utc)
    exp = approval.expires_at
    if exp.tzinfo is None:
        exp = exp.replace(tzinfo=timezone.utc)
    if now > exp:
        approval.status = "EXPIRED"
        db.commit()
        raise ValueError(f"Approval '{approval_id}' has expired and cannot be replayed.")

    action = db.get(ActionProposal, approval.action_id)
    if not action:
        raise KeyError("Associated action proposal missing.")

    evidence = json.loads(approval.supporting_evidence_json or "[]")
    if decision.upper() == "REJECT":
        approval.status = "REJECTED"
        action.status = "REJECTED"
        db.add(
            ApprovalDecision(
                approval_id=approval.id,
                organization_id=organization_id,
                decided_by=decided_by,
                channel=channel,
                decision="REJECTED",
                comment=comment or "Rejected by owner.",
            )
        )
        before = capture_before_state(organization_id, action.action_type, action.target_resource)
        receipt = record_effectproof_receipt(
            db,
            action_id=action.id,
            organization_id=organization_id,
            user_id=action.user_id,
            requesting_agent=action.requesting_agent,
            agent_version=action.agent_version,
            original_user_instruction=action.original_instruction,
            normalized_action_plan=json.loads(action.normalized_plan_json),
            input_data_references=evidence,
            data_provenance="human_rejected",
            target_resource=action.target_resource,
            permission_requirements={"required_level": action.required_level},
            risk_assessment=json.loads(action.risk_assessment_json),
            approval_record={"decided_by": decided_by, "channel": channel, "status": "REJECTED", "comment": comment},
            execution_event={"executed": False},
            before_state=before,
            expected_result=json.loads(action.expected_result_json),
            actual_result=before,
            verification_status="REJECTED",
            verification_notes="Operation rejected by human reviewer.",
        )
        return {
            "approval_id": approval.id,
            "action_id": action.id,
            "status": "REJECTED",
            "receipt_id": receipt.id,
        }

    # APPROVE (optionally with edited payload)
    approval.status = "APPROVED"
    db.add(
        ApprovalDecision(
            approval_id=approval.id,
            organization_id=organization_id,
            decided_by=decided_by,
            channel=channel,
            decision="EDITED" if edited_payload is not None else "APPROVED",
            edited_payload_json=json.dumps(edited_payload) if edited_payload is not None else None,
            comment=comment,
        )
    )
    db.commit()

    exec_res = execute_and_verify_action(
        db,
        action=action,
        decided_by=decided_by,
        channel=channel,
        supporting_evidence=evidence,
        data_provenance="human_approved_operation",
        override_payload=edited_payload,
        verification_reachable=verification_reachable,
    )
    return {
        "approval_id": approval.id,
        "action_id": action.id,
        **exec_res,
    }
