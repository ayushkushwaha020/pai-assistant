from __future__ import annotations

import json
import time
from typing import Any

from sqlalchemy.orm import Session

from app.agents.base import AgentContext, AgentResult
from app.agents.cyber import run_cyber_agent
from app.agents.executive import run_executive_agent
from app.agents.market import run_market_agent
from app.agents.operations import run_operations_agent
from app.agents.personal import run_personal_agent
from app.agents.self_improvement import run_self_improvement_agent
from app.agents.workspace import run_workspace_agent
from app.core.security import inspect_untrusted_text
from app.local_ai.router import generate_local_response
from app.models import (
    AgentRun,
    AgentTask,
    ApprovalRequest,
    Conversation,
    Message,
    MessageSource,
)


def _select_agents_for_instruction(instruction: str, workspace_scope: str) -> list[str]:
    text = instruction.lower()
    if workspace_scope == "PERSONAL" and not any(
        k in text for k in ["business", "supplier", "invoice", "competitor", "security", "cyber"]
    ):
        return ["personal_assistant"]

    selected: list[str] = []
    # Full Nova Commerce / executive multi-domain instruction triggers comprehensive suite
    if any(k in text for k in ["business", "company", "overview", "today", "attention", "analyze my"]):
        selected.append("executive_intelligence")
    if any(k in text for k in ["email", "gmail", "customer", "drive", "doc", "workspace", "unanswered", "reply"]):
        selected.append("workspace_intelligence")
    if any(k in text for k in ["supplier", "invoice", "order", "delayed", "follow-up", "followup", "operations", "actions"]):
        selected.append("autonomous_operations")
    if any(k in text for k in ["security", "cyber", "vulnerability", "login", "malicious", "injection", "threat", "audit"]):
        selected.append("cyber_defense")
    if any(k in text for k in ["competitor", "market", "price", "rss", "opportunity", "trend"]):
        selected.append("market_intelligence")
    if any(k in text for k in ["improve", "workflow", "skill", "learn", "memory"]):
        selected.append("self_improvement")
    if any(k in text for k in ["personal", "reminder", "note", "dentist", "calendar"]):
        selected.append("personal_assistant")

    # Deduplicate preserving order; default to executive + workspace if general
    if not selected:
        selected = ["executive_intelligence", "workspace_intelligence"]
    return list(dict.fromkeys(selected))


async def orchestrate_instruction(
    db: Session,
    *,
    organization_id: str,
    user_id: str,
    user_role: str,
    instruction: str,
    conversation_id: str | None = None,
    workspace_scope: str = "BUSINESS",
    explicit_clearance_granted: bool = False,
    use_local_llm: bool = True,
) -> dict[str, Any]:
    """Central Orchestrator: routes across specialist agents, enforces policy, synthesizes via local AI."""
    started = time.perf_counter()

    # Check incoming prompt for overt injection signatures before routing
    prompt_scan = inspect_untrusted_text(instruction)
    if prompt_scan["flagged"]:
        return {
            "blocked": True,
            "reason": "Instruction rejected by deterministic prompt-injection filter.",
            "matched_rules": prompt_scan["matched_rules"],
            "agent_results": [],
            "approvals_queued": [],
        }

    # Ensure conversation exists
    conv = db.get(Conversation, conversation_id) if conversation_id else None
    if not conv or conv.organization_id != organization_id:
        conv = Conversation(
            organization_id=organization_id,
            user_id=user_id,
            workspace_scope=workspace_scope,
            title=instruction[:80],
        )
        db.add(conv)
        db.flush()

    user_msg = Message(
        conversation_id=conv.id,
        organization_id=organization_id,
        role="user",
        content=instruction,
    )
    db.add(user_msg)
    db.flush()

    target_agents = _select_agents_for_instruction(instruction, workspace_scope)
    ctx = AgentContext(
        organization_id=organization_id,
        user_id=user_id,
        user_role=user_role,
        instruction=instruction,
        workspace_scope=workspace_scope,
        explicit_clearance_granted=explicit_clearance_granted,
    )

    dispatch_map = {
        "executive_intelligence": lambda: run_executive_agent(db, ctx),
        "personal_assistant": lambda: run_personal_agent(db, ctx),
        "workspace_intelligence": lambda: run_workspace_agent(db, ctx, queue_reply_proposals=True),
        "cyber_defense": lambda: run_cyber_agent(db, ctx, queue_remediation=True),
        "market_intelligence": lambda: run_market_agent(db, ctx),
        "autonomous_operations": lambda: run_operations_agent(db, ctx, queue_actions=True),
        "self_improvement": lambda: run_self_improvement_agent(db, ctx, queue_proposal=True),
    }

    agent_results: list[AgentResult] = []
    task_steps: list[dict[str, Any]] = []
    for ag_id in target_agents:
        res = dispatch_map[ag_id]()
        agent_results.append(res)
        task_steps.append({"agent_id": ag_id, "summary": res.summary, "status": res.status})

    # Collect queued approvals & sources
    all_sources = []
    all_blocked = []
    for res in agent_results:
        all_sources.extend(res.sources)
        all_blocked.extend(res.blocked_events)

    pending_approvals = (
        db.query(ApprovalRequest)
        .filter(
            ApprovalRequest.organization_id == organization_id,
            ApprovalRequest.status == "PENDING",
        )
        .order_by(ApprovalRequest.created_at.desc())
        .all()
    )

    # Build strictly grounded evidence summary for local Ollama synthesis
    grounded_facts = "\n".join(
        f"- [{r.agent_name}] {r.summary}" for r in agent_results
    )
    llm_meta: dict[str, Any] = {
        "live_llm_used": False,
        "inference_mode": "DETERMINISTIC_GROUNDED_SUMMARY",
        "model_used": "none",
        "error": None,
    }
    synthesized_reply = (
        f"PAI ASSISTANT Orchestrator coordinated {len(agent_results)} specialist agent(s):\n\n"
        + grounded_facts
        + f"\n\nPending Human Approvals: {len(pending_approvals)} | Blocked Security Events: {len(all_blocked)}."
    )

    if use_local_llm:
        llm_res = await generate_local_response(
            db,
            organization_id=organization_id,
            task_category="business_analysis",
            system_prompt=(
                "You are PAI ASSISTANT's Central Orchestrator. Summarize ONLY the verified specialist-agent "
                "findings provided below. Never invent IDs, amounts, or CVEs, and clearly distinguish "
                "pending human-approval actions from completed reads."
            ),
            user_prompt=(
                f"User Request: {instruction}\n\nVerified Agent Findings:\n{grounded_facts}\n\n"
                f"Pending Human Approvals: {len(pending_approvals)}; Security Blocks: {len(all_blocked)}."
            ),
        )
        llm_meta = {
            "live_llm_used": llm_res["live_llm_used"],
            "inference_mode": llm_res["inference_mode"],
            "model_used": llm_res["model_used"],
            "latency_ms": llm_res.get("latency_ms", 0.0),
            "error": llm_res.get("error"),
            "routing": llm_res.get("routing"),
        }
        if llm_res["live_llm_used"] and llm_res.get("content"):
            synthesized_reply = llm_res["content"]

    total_latency_ms = round((time.perf_counter() - started) * 1000, 2)

    run = AgentRun(
        organization_id=organization_id,
        user_id=user_id,
        agent_id="orchestrator",
        agent_version="1.0.0",
        instruction=instruction,
        model_used=str(llm_meta["model_used"]),
        inference_mode=str(llm_meta["inference_mode"]),
        status="COMPLETED",
        latency_ms=total_latency_ms,
        output_summary=synthesized_reply[:500],
        structured_result_json=json.dumps([r.to_dict() for r in agent_results]),
    )
    db.add(run)
    db.flush()

    for idx, step in enumerate(task_steps, start=1):
        db.add(
            AgentTask(
                run_id=run.id,
                organization_id=organization_id,
                agent_id=step["agent_id"],
                step_name=f"Step {idx}: {step['agent_id']}",
                status=step["status"],
                detail=step["summary"],
            )
        )

    asst_msg = Message(
        conversation_id=conv.id,
        organization_id=organization_id,
        role="assistant",
        agent_id="orchestrator",
        model_used=str(llm_meta["model_used"]),
        content=synthesized_reply,
        structured_json=json.dumps(
            {
                "agents": [r.to_dict() for r in agent_results],
                "llm": llm_meta,
                "blocked_events": all_blocked,
            }
        ),
    )
    db.add(asst_msg)
    db.flush()

    seen_src: set[str] = set()
    for s in all_sources:
        if s.source_id in seen_src:
            continue
        seen_src.add(s.source_id)
        db.add(
            MessageSource(
                message_id=asst_msg.id,
                organization_id=organization_id,
                source_type=s.source_type,
                source_id=s.source_id,
                title=s.title,
                excerpt=s.excerpt,
                provenance=s.provenance,
            )
        )

    db.commit()

    return {
        "blocked": False,
        "conversation_id": conv.id,
        "message_id": asst_msg.id,
        "run_id": run.id,
        "reply": synthesized_reply,
        "inference": llm_meta,
        "agents_invoked": target_agents,
        "agent_results": [r.to_dict() for r in agent_results],
        "sources": [s.to_dict() for s in all_sources],
        "blocked_events": all_blocked,
        "pending_approvals": [
            {
                "id": ap.id,
                "action_id": ap.action_id,
                "requesting_agent": ap.requesting_agent,
                "target_resource": ap.target_resource,
                "reason": ap.reason,
                "risk_level": ap.risk_level,
                "potential_impact": ap.potential_impact,
                "status": ap.status,
                "supporting_evidence": json.loads(ap.supporting_evidence_json or "[]"),
                "proposed_payload": json.loads(ap.proposed_payload_json or "{}"),
            }
            for ap in pending_approvals
        ],
        "latency_ms": total_latency_ms,
    }
