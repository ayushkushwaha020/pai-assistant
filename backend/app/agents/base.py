from __future__ import annotations

from dataclasses import dataclass, field
from typing import Any


@dataclass
class SourceRef:
    source_type: str
    source_id: str
    title: str
    excerpt: str
    provenance: str

    def to_dict(self) -> dict[str, str]:
        return {
            "source_type": self.source_type,
            "source_id": self.source_id,
            "title": self.title,
            "excerpt": self.excerpt,
            "provenance": self.provenance,
        }


@dataclass
class AgentContext:
    organization_id: str
    user_id: str
    user_role: str
    instruction: str
    workspace_scope: str = "BUSINESS"
    explicit_clearance_granted: bool = False


@dataclass
class AgentResult:
    agent_id: str
    agent_name: str
    summary: str
    findings: list[dict[str, Any]] = field(default_factory=list)
    sources: list[SourceRef] = field(default_factory=list)
    proposed_actions: list[dict[str, Any]] = field(default_factory=list)
    blocked_events: list[dict[str, Any]] = field(default_factory=list)
    status: str = "COMPLETED"

    def to_dict(self) -> dict[str, Any]:
        return {
            "agent_id": self.agent_id,
            "agent_name": self.agent_name,
            "summary": self.summary,
            "findings": self.findings,
            "sources": [s.to_dict() for s in self.sources],
            "proposed_actions": self.proposed_actions,
            "blocked_events": self.blocked_events,
            "status": self.status,
        }
