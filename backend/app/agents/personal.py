from __future__ import annotations

from sqlalchemy.orm import Session

from app.agents.base import AgentContext, AgentResult, SourceRef
from app.models import BusinessDocument, PersonalNote, PersonalReminder


def run_personal_agent(db: Session, ctx: AgentContext) -> AgentResult:
    """Personal Assistant Agent: operates strictly in PERSONAL scope, isolated from org memory."""
    notes = (
        db.query(PersonalNote)
        .filter(PersonalNote.user_id == ctx.user_id)
        .order_by(PersonalNote.created_at.desc())
        .all()
    )
    reminders = (
        db.query(PersonalReminder)
        .filter(PersonalReminder.user_id == ctx.user_id)
        .all()
    )
    personal_docs = (
        db.query(BusinessDocument)
        .filter(BusinessDocument.workspace == "PERSONAL")
        .all()
    )

    sources = [
        SourceRef(
            source_type="personal_note",
            source_id=n.id,
            title=n.title,
            excerpt=n.content[:140],
            provenance="personal_workspace (isolated from business memory)",
        )
        for n in notes
    ]
    findings = [
        {
            "type": "PERSONAL_SUMMARY",
            "notes_count": len(notes),
            "pending_reminders": [
                {"id": r.id, "title": r.title, "due_at": r.due_at, "status": r.status}
                for r in reminders
                if r.status == "PENDING"
            ],
            "personal_docs": [d.title for d in personal_docs],
            "privacy_boundary": "Personal records have share_with_org_memory=False and are excluded from Nova Commerce memory.",
        }
    ]
    return AgentResult(
        agent_id="personal_assistant",
        agent_name="Personal Assistant Agent",
        summary=f"Personal Assistant reviewed {len(notes)} note(s) and {len(reminders)} reminder(s) inside isolated personal scope.",
        findings=findings,
        sources=sources,
    )
