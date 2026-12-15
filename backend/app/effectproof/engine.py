from __future__ import annotations

import json
from datetime import datetime, timezone
from typing import Any

from sqlalchemy import func
from sqlalchemy.orm import Session

from app.core.security import canonical_json, sha256_hex
from app.effectproof.signer import (
    GENESIS_HASH,
    EffectProofKeyManager,
    compute_chain_hash,
)
from app.effectproof.verifier import verify_actual_outcome
from app.models import (
    EffectProofReceipt,
    EvidenceRecord,
    EvidenceSignature,
    IntegrityCheckRun,
)


def _core_evidence_dict(
    *,
    action_id: str,
    organization_id: str,
    user_id: str,
    requesting_agent: str,
    agent_version: str,
    original_user_instruction: str,
    normalized_action_plan: dict[str, Any],
    input_data_references: list[str],
    data_provenance: str,
    target_resource: str,
    permission_requirements: dict[str, Any],
    risk_assessment: dict[str, Any],
    approval_record: dict[str, Any],
    execution_event: dict[str, Any],
    before_state: dict[str, Any],
    expected_result: dict[str, Any],
    actual_result: dict[str, Any],
    verification_status: str,
    timestamp_iso: str,
) -> dict[str, Any]:
    return {
        "action_id": action_id,
        "organization_id": organization_id,
        "user_id": user_id,
        "requesting_agent": requesting_agent,
        "agent_version": agent_version,
        "original_user_instruction": original_user_instruction,
        "normalized_action_plan": normalized_action_plan,
        "input_data_references": input_data_references,
        "data_provenance": data_provenance,
        "target_resource": target_resource,
        "permission_requirements": permission_requirements,
        "risk_assessment": risk_assessment,
        "approval_record": approval_record,
        "execution_event": execution_event,
        "before_state": before_state,
        "expected_result": expected_result,
        "actual_result": actual_result,
        "verification_status": verification_status,
        "timestamp_iso": timestamp_iso,
    }


def record_effectproof_receipt(
    db: Session,
    *,
    action_id: str,
    organization_id: str,
    user_id: str,
    requesting_agent: str,
    agent_version: str,
    original_user_instruction: str,
    normalized_action_plan: dict[str, Any],
    input_data_references: list[str],
    data_provenance: str,
    target_resource: str,
    permission_requirements: dict[str, Any],
    risk_assessment: dict[str, Any],
    approval_record: dict[str, Any],
    execution_event: dict[str, Any],
    before_state: dict[str, Any],
    expected_result: dict[str, Any],
    actual_result: dict[str, Any],
    verification_status: str,
    verification_notes: str = "",
) -> EffectProofReceipt:
    """Persists an append-only, hash-chained, Ed25519-signed EffectProof receipt."""
    latest = (
        db.query(EffectProofReceipt)
        .order_by(EffectProofReceipt.sequence_number.desc())
        .first()
    )
    seq = 1 if not latest else (latest.sequence_number + 1)
    previous_hash = GENESIS_HASH if not latest else latest.chain_hash
    timestamp_iso = datetime.now(timezone.utc).isoformat()

    core = _core_evidence_dict(
        action_id=action_id,
        organization_id=organization_id,
        user_id=user_id,
        requesting_agent=requesting_agent,
        agent_version=agent_version,
        original_user_instruction=original_user_instruction,
        normalized_action_plan=normalized_action_plan,
        input_data_references=input_data_references,
        data_provenance=data_provenance,
        target_resource=target_resource,
        permission_requirements=permission_requirements,
        risk_assessment=risk_assessment,
        approval_record=approval_record,
        execution_event=execution_event,
        before_state=before_state,
        expected_result=expected_result,
        actual_result=actual_result,
        verification_status=verification_status,
        timestamp_iso=timestamp_iso,
    )

    evidence_hash = sha256_hex(canonical_json(core))
    chain_hash = compute_chain_hash(seq, previous_hash, evidence_hash)
    key_mgr = EffectProofKeyManager()
    sig_b64, pub_b64 = key_mgr.sign_digest(chain_hash)

    receipt = EffectProofReceipt(
        sequence_number=seq,
        action_id=action_id,
        organization_id=organization_id,
        user_id=user_id,
        requesting_agent=requesting_agent,
        agent_version=agent_version,
        original_user_instruction=original_user_instruction,
        normalized_action_plan_json=canonical_json(normalized_action_plan),
        input_data_references_json=canonical_json(input_data_references),
        data_provenance=data_provenance,
        target_resource=target_resource,
        permission_requirements_json=canonical_json(permission_requirements),
        risk_assessment_json=canonical_json(risk_assessment),
        approval_record_json=canonical_json(approval_record),
        execution_event_json=canonical_json(execution_event),
        before_state_json=canonical_json(before_state),
        expected_result_json=canonical_json(expected_result),
        actual_result_json=canonical_json(actual_result),
        verification_status=verification_status,
        verification_notes=verification_notes,
        timestamp_iso=timestamp_iso,
        previous_hash=previous_hash,
        evidence_hash=evidence_hash,
        chain_hash=chain_hash,
        signature_b64=sig_b64,
        public_key_b64=pub_b64,
    )
    db.add(receipt)
    db.flush()

    db.add(
        EvidenceRecord(
            receipt_id=receipt.id,
            organization_id=organization_id,
            record_type="EFFECTPROOF_CORE",
            payload_json=canonical_json(core),
            payload_sha256=evidence_hash,
        )
    )
    db.add(
        EvidenceSignature(
            receipt_id=receipt.id,
            algorithm="Ed25519",
            public_key_b64=pub_b64,
            signature_b64=sig_b64,
            signed_digest=chain_hash,
        )
    )
    db.commit()
    db.refresh(receipt)
    return receipt


def _recompute_receipt_evidence_hash(r: EffectProofReceipt) -> str:
    core = _core_evidence_dict(
        action_id=r.action_id,
        organization_id=r.organization_id,
        user_id=r.user_id,
        requesting_agent=r.requesting_agent,
        agent_version=r.agent_version,
        original_user_instruction=r.original_user_instruction,
        normalized_action_plan=json.loads(r.normalized_action_plan_json),
        input_data_references=json.loads(r.input_data_references_json),
        data_provenance=r.data_provenance,
        target_resource=r.target_resource,
        permission_requirements=json.loads(r.permission_requirements_json),
        risk_assessment=json.loads(r.risk_assessment_json),
        approval_record=json.loads(r.approval_record_json),
        execution_event=json.loads(r.execution_event_json),
        before_state=json.loads(r.before_state_json),
        expected_result=json.loads(r.expected_result_json),
        actual_result=json.loads(r.actual_result_json),
        verification_status=r.verification_status,
        timestamp_iso=r.timestamp_iso,
    )
    return sha256_hex(canonical_json(core))


def verify_single_receipt(db: Session, receipt: EffectProofReceipt) -> dict[str, Any]:
    """Cryptographically verifies a receipt's signature, hash, and live post-state if applicable."""
    expected_evidence_hash = _recompute_receipt_evidence_hash(receipt)
    hash_valid = expected_evidence_hash == receipt.evidence_hash
    expected_chain = compute_chain_hash(
        receipt.sequence_number, receipt.previous_hash, expected_evidence_hash
    )
    chain_valid = expected_chain == receipt.chain_hash
    sig_valid = EffectProofKeyManager.verify_signature(
        receipt.chain_hash, receipt.signature_b64, receipt.public_key_b64
    )

    state_check = {"status": receipt.verification_status, "checked_live": False}
    if receipt.verification_status in {"VERIFIED", "SUCCEEDED"}:
        plan = json.loads(receipt.normalized_action_plan_json)
        action_type = plan.get("action_type", "")
        expected_res = json.loads(receipt.expected_result_json)
        if action_type and expected_res:
            live_status, live_actual, live_notes = verify_actual_outcome(
                organization_id=receipt.organization_id,
                action_type=action_type,
                target_resource=receipt.target_resource,
                expected_result=expected_res,
            )
            state_check = {
                "status": live_status,
                "actual_result": live_actual,
                "notes": live_notes,
                "checked_live": True,
            }

    return {
        "receipt_id": receipt.id,
        "sequence_number": receipt.sequence_number,
        "hash_valid": hash_valid,
        "chain_valid": chain_valid,
        "signature_valid": sig_valid,
        "tampered": not (hash_valid and chain_valid and sig_valid),
        "state_check": state_check,
    }


def verify_chain_integrity(db: Session, organization_id: str) -> dict[str, Any]:
    """Audits the entire append-only EffectProof hash chain to detect historical tampering."""
    receipts = (
        db.query(EffectProofReceipt)
        .order_by(EffectProofReceipt.sequence_number.asc())
        .all()
    )
    tampered_ids: list[str] = []
    valid_count = 0
    prev_hash = GENESIS_HASH

    for idx, r in enumerate(receipts, start=1):
        seq_ok = r.sequence_number == idx
        prev_ok = r.previous_hash == prev_hash
        expected_ev = _recompute_receipt_evidence_hash(r)
        ev_ok = expected_ev == r.evidence_hash
        expected_ch = compute_chain_hash(r.sequence_number, r.previous_hash, expected_ev)
        ch_ok = expected_ch == r.chain_hash
        sig_ok = EffectProofKeyManager.verify_signature(
            r.chain_hash, r.signature_b64, r.public_key_b64
        )
        if seq_ok and prev_ok and ev_ok and ch_ok and sig_ok:
            valid_count += 1
        else:
            tampered_ids.append(r.id)
        prev_hash = r.chain_hash

    chain_intact = len(tampered_ids) == 0
    org_count = (
        db.query(func.count(EffectProofReceipt.id))
        .filter(EffectProofReceipt.organization_id == organization_id)
        .scalar()
        or 0
    )
    run = IntegrityCheckRun(
        organization_id=organization_id,
        total_receipts=len(receipts),
        valid_receipts=valid_count,
        tampered_receipt_ids_json=json.dumps(tampered_ids),
        chain_intact=chain_intact,
    )
    db.add(run)
    db.commit()

    return {
        "check_run_id": run.id,
        "total_receipts": len(receipts),
        "organization_receipts": org_count,
        "valid_receipts": valid_count,
        "tampered_receipt_ids": tampered_ids,
        "chain_intact": chain_intact,
    }
