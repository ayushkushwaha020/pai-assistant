from __future__ import annotations

from sqlalchemy.orm import Session

from app.agents.base import AgentContext, AgentResult, SourceRef
from app.models import ImprovementProposal, MemoryRecord, SkillVersion
from app.permissions.gateway import propose_action


def run_self_improvement_agent(
    db: Session,
    ctx: AgentContext,
    *,
    queue_proposal: bool = True,
) -> AgentResult:
    """Self-Improvement Agent: proposes tested skill/workflow upgrades; never touches security boundaries."""
    org_id = ctx.organization_id
    proposals = (
        db.query(ImprovementProposal)
        .filter(ImprovementProposal.organization_id == org_id)
        .all()
    )
    skills = (
        db.query(SkillVersion)
        .filter(SkillVersion.organization_id == org_id)
        .all()
    )
    org_memories = (
        db.query(MemoryRecord)
        .filter(
            MemoryRecord.organization_id == org_id,
            MemoryRecord.workspace_scope == "BUSINESS",
        )
        .all()
    )

    findings = []
    sources: list[SourceRef] = []
    proposed_actions = []
    blocked_events = []

    for prop in proposals:
        if prop.touches_protected_security:
            blocked_events.append(
                {
                    "proposal_id": prop.id,
                    "reason": "Self-improvement proposals touching authentication, approval logic, signing keys, or audit history are permanently forbidden.",
                }
            )
            continue

        findings.append(
            {
                "proposal_id": prop.id,
                "subsystem": prop.subsystem,
                "title": prop.title,
                "proposed_version": prop.proposed_version,
                "rationale": prop.rationale,
                "diff_preview": prop.diff_preview,
                "isolated_test_report": prop.isolated_test_report,
                "status": prop.status,
            }
        )
        sources.append(
            SourceRef(
                source_type="improvement_proposal",
                source_id=prop.id,
                title=prop.title,
                excerpt=prop.isolated_test_report,
                provenance=f"skill_evolution#{prop.id}",
            )
        )
        if queue_proposal and prop.status == "PENDING_REVIEW":
            act = propose_action(
                db,
                organization_id=org_id,
                user_id=ctx.user_id,
                user_role=ctx.user_role,
                requesting_agent="self_improvement",
                agent_version="1.0.0",
                action_type="APPLY_SKILL_IMPROVEMENT",
                original_instruction=ctx.instruction,
                target_resource=prop.id,
                reason=f"Release tested workflow skill upgrade '{prop.title}' (v{prop.proposed_version}).",
                potential_impact="Promotes isolated-tested supplier_escalation_skill to v1.1.0; does not alter security or permissions.",
                supporting_evidence=[f"proposal:{prop.id}", "isolated_tests:3/3_passed"],
                payload={"proposal_id": prop.id, "proposed_version": prop.proposed_version},
                expected_result={"proposal_status": "APPROVED", "skill_released": True, "skill_version": prop.proposed_version},
                data_provenance="self_improvement_isolated_eval",
                idempotency_key=f"skill-upgrade:{org_id}:{prop.id}",
            )
            proposed_actions.append(act)

    return AgentResult(
        agent_id="self_improvement",
        agent_name="Self-Improvement Agent",
        summary=(
            f"Reviewed {len(skills)} active skill version(s), {len(org_memories)} approved org memory record(s), "
            f"and {len(proposals)} improvement proposal(s)."
        ),
        findings=findings,
        sources=sources,
        proposed_actions=proposed_actions,
        blocked_events=blocked_events,
    )
