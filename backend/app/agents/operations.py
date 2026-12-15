from __future__ import annotations

from sqlalchemy.orm import Session

from app.agents.base import AgentContext, AgentResult, SourceRef
from app.models import CustomerOrder, Invoice, Supplier
from app.permissions.gateway import propose_action


def run_operations_agent(
    db: Session,
    ctx: AgentContext,
    *,
    queue_actions: bool = True,
) -> AgentResult:
    """Autonomous Operations Agent: identifies overdue invoices & delayed orders; queues guarded actions."""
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

    findings = []
    sources: list[SourceRef] = []
    proposed_actions = []

    for inv in overdue_invoices:
        sup = (
            db.query(Supplier)
            .filter(Supplier.id == inv.supplier_id, Supplier.organization_id == org_id)
            .first()
        )
        findings.append(
            {
                "type": "OVERDUE_SUPPLIER_INVOICE",
                "invoice_id": inv.id,
                "supplier_id": inv.supplier_id,
                "supplier_name": inv.supplier_name,
                "amount_usd": inv.amount_usd,
                "days_overdue": inv.days_overdue,
                "linked_order_id": inv.linked_order_id,
                "summary": inv.summary,
            }
        )
        sources.append(
            SourceRef(
                source_type="invoice",
                source_id=inv.id,
                title=f"Overdue {inv.id} — {inv.supplier_name}",
                excerpt=inv.summary,
                provenance=inv.source_document,
            )
        )
        if queue_actions and sup:
            followup_msg = (
                f"Dear {sup.name} Billing Team,\n\n"
                f"Regarding overdue invoice {inv.id} (${inv.amount_usd:,.2f}), Nova Commerce is expediting "
                f"remittance settlement today. Please release shipment hold on NC-PRO-X1 Batch #44 for {inv.linked_order_id} "
                f"upon wire confirmation.\n\nRegards,\nNova Commerce Operations"
            )
            prop = propose_action(
                db,
                organization_id=org_id,
                user_id=ctx.user_id,
                user_role=ctx.user_role,
                requesting_agent="autonomous_operations",
                agent_version="1.0.0",
                action_type="SEND_SUPPLIER_FOLLOWUP",
                original_instruction=ctx.instruction,
                target_resource=sup.id,
                reason=f"Send overdue invoice follow-up to {sup.name} for {inv.id} (${inv.amount_usd:,.2f}) blocking {inv.linked_order_id}.",
                potential_impact=f"Dispatches external supplier communication to {sup.contact_email} and updates supplier follow-up log.",
                supporting_evidence=[f"invoice:{inv.id}", f"supplier:{sup.id}", f"order:{inv.linked_order_id}"],
                payload={
                    "invoice_id": inv.id,
                    "supplier_email": sup.contact_email,
                    "subject": f"Remittance & Hold Release Request: {inv.id}",
                    "message_body": followup_msg,
                },
                expected_result={"expect_non_null_fields": ["last_followup_at"]},
                data_provenance="authorized_business_records",
                idempotency_key=f"sup-followup:{org_id}:{inv.id}",
            )
            proposed_actions.append(prop)

    for order in delayed_orders:
        findings.append(
            {
                "type": "DELAYED_CUSTOMER_ORDER",
                "order_id": order.id,
                "customer_name": order.customer_name,
                "customer_email": order.customer_email,
                "sku": order.sku,
                "order_value_usd": order.order_value_usd,
                "delay_reason": order.delay_reason,
                "customer_notified": order.customer_notified,
            }
        )
        sources.append(
            SourceRef(
                source_type="order",
                source_id=order.id,
                title=f"Delayed Order {order.id} — {order.customer_name}",
                excerpt=f"{order.quantity}x {order.sku} (${order.order_value_usd:,.2f}); {order.delay_reason}",
                provenance=f"synthetic_data/orders/orders.json#{order.id}",
            )
        )
        if queue_actions and not order.customer_notified:
            prop = propose_action(
                db,
                organization_id=org_id,
                user_id=ctx.user_id,
                user_role=ctx.user_role,
                requesting_agent="autonomous_operations",
                agent_version="1.0.0",
                action_type="NOTIFY_DELAYED_ORDER",
                original_instruction=ctx.instruction,
                target_resource=order.id,
                reason=f"Notify {order.customer_name} regarding delayed order {order.id} (${order.order_value_usd:,.2f}).",
                potential_impact=f"Sends customer delay notification to {order.customer_email} and sets customer_notified=true.",
                supporting_evidence=[f"order:{order.id}"],
                payload={
                    "order_id": order.id,
                    "customer_email": order.customer_email,
                    "message_body": (
                        f"Hello {order.customer_name},\n\n"
                        f"Your order {order.id} ({order.quantity}x {order.sku}) is currently experiencing a brief upstream fulfillment delay: "
                        f"{order.delay_reason} We are prioritizing dispatch and will share tracking immediately upon carrier scan."
                    ),
                },
                expected_result={"customer_notified": True},
                data_provenance="authorized_business_records",
                idempotency_key=f"notify-delay:{org_id}:{order.id}",
            )
            proposed_actions.append(prop)

    return AgentResult(
        agent_id="autonomous_operations",
        agent_name="Autonomous Operations Agent",
        summary=(
            f"Identified {len(overdue_invoices)} overdue supplier invoice(s) and {len(delayed_orders)} delayed customer order(s); "
            f"queued {len(proposed_actions)} guarded approval action(s)."
        ),
        findings=findings,
        sources=sources,
        proposed_actions=proposed_actions,
    )
