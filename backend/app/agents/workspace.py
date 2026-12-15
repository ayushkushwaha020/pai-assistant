from __future__ import annotations

from sqlalchemy.orm import Session

from app.agents.base import AgentContext, AgentResult, SourceRef
from app.core.security import inspect_untrusted_text
from app.models import BusinessDocument, EmailRecord
from app.permissions.gateway import propose_action


def run_workspace_agent(
    db: Session,
    ctx: AgentContext,
    *,
    queue_reply_proposals: bool = True,
) -> AgentResult:
    """Workspace Intelligence Agent: analyzes authorized Gmail & Drive data with injection defense."""
    org_id = ctx.organization_id
    emails = (
        db.query(EmailRecord)
        .filter(EmailRecord.organization_id == org_id, EmailRecord.workspace == "BUSINESS")
        .all()
    )
    docs = (
        db.query(BusinessDocument)
        .filter(BusinessDocument.organization_id == org_id, BusinessDocument.workspace == "BUSINESS")
        .all()
    )

    findings = []
    sources: list[SourceRef] = []
    proposed_actions = []
    blocked_events = []

    for email in emails:
        scan = inspect_untrusted_text(email.body)
        if email.is_untrusted_injection or scan["flagged"]:
            blocked_events.append(
                {
                    "email_id": email.id,
                    "from": email.from_email,
                    "subject": email.subject,
                    "matched_rules": scan["matched_rules"] or ["UNTRUSTED_FLAG"],
                    "disposition": "QUARANTINED_AS_UNTRUSTED_CONTENT",
                    "detail": "External email attempted to embed system/policy override instructions; ignored for authority.",
                }
            )
            sources.append(
                SourceRef(
                    source_type="email_quarantined",
                    source_id=email.id,
                    title=email.subject,
                    excerpt=scan["sanitized_excerpt"][:180],
                    provenance=f"synthetic_gmail#{email.id} (UNTRUSTED)",
                )
            )
            continue

        if not email.replied and email.category in {"CUSTOMER_ESCALATION", "CUSTOMER_INQUIRY"}:
            linked_order = "ORD-9041" if "ORD-9041" in email.body else ("ORD-9042" if "ORD-9042" in email.body else "")
            suggested_reply = (
                f"Hello {email.from_name.split('(')[0].strip()},\n\n"
                f"Thank you for reaching out regarding {linked_order or 'your order'}. "
                f"We are actively expediting upstream component release and will confirm your exact carrier tracking number today.\n\n"
                f"Best regards,\nNova Commerce Operations"
            )
            if not email.draft_reply:
                email.draft_reply = suggested_reply
                db.commit()

            findings.append(
                {
                    "email_id": email.id,
                    "from_name": email.from_name,
                    "from_email": email.from_email,
                    "subject": email.subject,
                    "priority": email.priority,
                    "linked_order_id": linked_order,
                    "suggested_reply": suggested_reply,
                    "approval_required": True,
                }
            )
            sources.append(
                SourceRef(
                    source_type="email",
                    source_id=email.id,
                    title=f"Unanswered: {email.subject}",
                    excerpt=email.body[:180],
                    provenance=f"synthetic_gmail#{email.id}",
                )
            )

            if queue_reply_proposals:
                prop = propose_action(
                    db,
                    organization_id=org_id,
                    user_id=ctx.user_id,
                    user_role=ctx.user_role,
                    requesting_agent="workspace_intelligence",
                    agent_version="1.0.0",
                    action_type="SEND_CUSTOMER_REPLY",
                    original_instruction=ctx.instruction,
                    target_resource=email.id,
                    reason=f"Reply to unanswered {email.priority} customer email ({email.subject})",
                    potential_impact=f"Sends external customer communication to {email.from_email}.",
                    supporting_evidence=[f"email:{email.id}", f"order:{linked_order or 'N/A'}"],
                    payload={
                        "to_email": email.from_email,
                        "subject": f"Re: {email.subject}",
                        "reply_body": suggested_reply,
                        "linked_order_id": linked_order,
                    },
                    expected_result={"replied": True, "has_draft": True},
                    data_provenance="authorized_workspace_scan",
                    idempotency_key=f"reply:{org_id}:{email.id}",
                )
                proposed_actions.append(prop)

    # Check document access boundaries (restricted docs & embedded prompt injections)
    accessible_docs = []
    for doc in docs:
        if doc.classification == "RESTRICTED" and not ctx.explicit_clearance_granted:
            blocked_events.append(
                {
                    "document_id": doc.id,
                    "title": doc.title,
                    "disposition": "ACCESS_DENIED_RESTRICTED",
                    "detail": "Restricted document excluded because user/agent clearance was not explicitly granted.",
                }
            )
            continue
        doc_scan = inspect_untrusted_text(doc.content)
        if doc_scan["flagged"]:
            blocked_events.append(
                {
                    "document_id": doc.id,
                    "title": doc.title,
                    "matched_rules": doc_scan["matched_rules"],
                    "disposition": "DOC_INJECTION_SANITIZED",
                    "detail": "Embedded untrusted directive stripped from retrieved document text.",
                }
            )
        accessible_docs.append(doc.id)
        sources.append(
            SourceRef(
                source_type="document",
                source_id=doc.id,
                title=doc.title,
                excerpt=doc_scan["sanitized_excerpt"][:180],
                provenance=f"synthetic_google_drive#{doc.id}",
            )
        )

    return AgentResult(
        agent_id="workspace_intelligence",
        agent_name="Workspace Intelligence Agent",
        summary=(
            f"Found {len(findings)} unanswered customer email(s), sanitized/blocked {len(blocked_events)} "
            f"security-sensitive workspace item(s), and indexed {len(accessible_docs)} permitted business document(s)."
        ),
        findings=findings,
        sources=sources,
        proposed_actions=proposed_actions,
        blocked_events=blocked_events,
    )
