from __future__ import annotations

from sqlalchemy.orm import Session

from app.agents.base import AgentContext, AgentResult, SourceRef
from app.models import (
    CustomerOrder,
    EmailRecord,
    Invoice,
    MarketObservation,
    SecurityEvent,
)


def run_executive_agent(db: Session, ctx: AgentContext) -> AgentResult:
    """Executive Intelligence Agent: top organizational risks, evidence, impact, recommendations."""
    org_id = ctx.organization_id
    overdue_invoices = (
        db.query(Invoice)
        .filter(Invoice.organization_id == org_id, Invoice.status == "OVERDUE")
        .all()
    )
    delayed_orders = (
        db.query(CustomerOrder)
        .filter(CustomerOrder.organization_id == org_id, CustomerOrder.status == "DELAYED")
        .all()
    )
    unanswered_emails = (
        db.query(EmailRecord)
        .filter(
            EmailRecord.organization_id == org_id,
            EmailRecord.replied.is_(False),
            EmailRecord.is_untrusted_injection.is_(False),
            EmailRecord.category.in_(["CUSTOMER_ESCALATION", "CUSTOMER_INQUIRY"]),
        )
        .all()
    )
    high_sec = (
        db.query(SecurityEvent)
        .filter(
            SecurityEvent.organization_id == org_id,
            SecurityEvent.severity.in_(["HIGH", "CRITICAL"]),
        )
        .all()
    )
    mkt_obs = (
        db.query(MarketObservation)
        .filter(MarketObservation.organization_id == org_id)
        .all()
    )

    findings = []
    sources: list[SourceRef] = []

    for inv in overdue_invoices:
        findings.append(
            {
                "priority": 1,
                "finding": f"Overdue supplier invoice {inv.id} (${inv.amount_usd:,.2f}) blocking {inv.linked_order_id}",
                "supporting_evidence": inv.summary,
                "source": inv.source_document,
                "business_impact": f"Blocks shipment of order {inv.linked_order_id} to Horizon Retail ($35,880.00 at risk).",
                "confidence": 0.96,
                "recommendation": f"Approve supplier remittance follow-up to {inv.supplier_name} and release chassis Batch #44.",
                "required_approval": "LEVEL_2 (Human approval required before external supplier communication)",
            }
        )
        sources.append(
            SourceRef(
                source_type="invoice",
                source_id=inv.id,
                title=f"{inv.id} — {inv.supplier_name}",
                excerpt=inv.summary,
                provenance=inv.source_document,
            )
        )

    for order in delayed_orders[:1]:
        findings.append(
            {
                "priority": 2,
                "finding": f"High-value delayed order {order.id} ({order.customer_name})",
                "supporting_evidence": order.delay_reason or "Delayed past promised ship date.",
                "source": f"customer_orders#{order.id}",
                "business_impact": f"${order.order_value_usd:,.2f} revenue and Dec 20 launch SLA at risk; customer_notified={order.customer_notified}.",
                "confidence": 0.94,
                "recommendation": "Send proactive status update and revised ETA after human review.",
                "required_approval": "LEVEL_2 (External customer message approval)",
            }
        )
        sources.append(
            SourceRef(
                source_type="order",
                source_id=order.id,
                title=f"Order {order.id} — {order.customer_name}",
                excerpt=f"Status {order.status}; value ${order.order_value_usd:,.2f}; {order.delay_reason}",
                provenance=f"synthetic_data/orders/orders.json#{order.id}",
            )
        )

    if unanswered_emails:
        findings.append(
            {
                "priority": 3,
                "finding": f"{len(unanswered_emails)} unanswered customer inquiry/escalation email(s)",
                "supporting_evidence": "; ".join(f"{e.id} from {e.from_name}: {e.subject}" for e in unanswered_emails),
                "source": ", ".join(e.id for e in unanswered_emails),
                "business_impact": "Slow customer response increases cancellation risk during Q4 launch window.",
                "confidence": 0.93,
                "recommendation": "Review drafted replies prepared by Workspace Intelligence Agent.",
                "required_approval": "LEVEL_2 (Approve drafted email replies before sending)",
            }
        )

    for evt in high_sec[:1]:
        findings.append(
            {
                "priority": 4,
                "finding": f"Cyber Defense alert {evt.id}: {evt.event_type} ({evt.severity})",
                "supporting_evidence": evt.summary,
                "source": f"security_events#{evt.id}",
                "business_impact": "Potential unauthorized access or prompt-injection policy attack detected and contained.",
                "confidence": 0.91,
                "recommendation": evt.recommended_remediation,
                "required_approval": f"{evt.approval_level} (Human review required for credential rotation)",
            }
        )

    for obs in mkt_obs[:1]:
        findings.append(
            {
                "priority": 5,
                "finding": f"Competitor move — {obs.competitor_name}: {obs.detected_change}",
                "supporting_evidence": obs.supporting_evidence,
                "source": obs.source_url,
                "business_impact": obs.possible_impact,
                "confidence": 0.85,
                "recommendation": obs.suggested_action,
                "required_approval": "LEVEL_0 / Strategic Decision (Human pricing decision)",
            }
        )

    summary = (
        f"Executive analysis complete for organization '{org_id}': identified {len(findings)} priority items "
        f"({len(overdue_invoices)} overdue invoice(s), {len(delayed_orders)} delayed order(s), "
        f"{len(unanswered_emails)} unanswered customer email(s), {len(high_sec)} high/critical security event(s))."
    )
    return AgentResult(
        agent_id="executive_intelligence",
        agent_name="Executive Intelligence Agent",
        summary=summary,
        findings=findings[:5],
        sources=sources,
    )
