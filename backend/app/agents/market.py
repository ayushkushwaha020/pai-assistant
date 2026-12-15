from __future__ import annotations

import xml.etree.ElementTree as ET
from typing import Any

import httpx
from sqlalchemy.orm import Session

from app.agents.base import AgentContext, AgentResult, SourceRef
from app.local_ai.router import is_local_only_enforced
from app.models import CompetitorProfile, IntelligenceAlert, MarketObservation


async def fetch_rss_feed_headlines(feed_url: str, *, local_only_enforced: bool) -> dict[str, Any]:
    """Optional public RSS check; respects Local-Only Mode strictly."""
    if local_only_enforced:
        return {
            "fetched": False,
            "reason": "Public RSS fetch skipped because Local-Only Mode is enforced.",
            "items": [],
        }
    try:
        async with httpx.AsyncClient(timeout=5.0) as client:
            resp = await client.get(feed_url)
            resp.raise_for_status()
        root = ET.fromstring(resp.text)
        items = []
        for item in root.findall(".//item")[:5]:
            items.append(
                {
                    "title": item.findtext("title", default=""),
                    "link": item.findtext("link", default=""),
                    "pubDate": item.findtext("pubDate", default=""),
                }
            )
        return {"fetched": True, "items": items}
    except Exception as exc:
        return {"fetched": False, "reason": str(exc), "items": []}


def run_market_agent(db: Session, ctx: AgentContext) -> AgentResult:
    """Market Intelligence Agent: separates verified observations from interpretations & uncertainty."""
    org_id = ctx.organization_id
    competitors = (
        db.query(CompetitorProfile)
        .filter(CompetitorProfile.organization_id == org_id)
        .all()
    )
    observations = (
        db.query(MarketObservation)
        .filter(MarketObservation.organization_id == org_id)
        .all()
    )
    alerts = (
        db.query(IntelligenceAlert)
        .filter(IntelligenceAlert.organization_id == org_id)
        .all()
    )
    local_only = is_local_only_enforced(db, org_id)

    findings = []
    sources: list[SourceRef] = []
    for obs in observations:
        findings.append(
            {
                "observation_id": obs.id,
                "competitor_name": obs.competitor_name,
                "source": obs.source,
                "source_url": obs.source_url,
                "publication_date": obs.publication_date,
                "event_date": obs.event_date,
                "observation_timestamp": obs.observation_timestamp,
                "verified_observed_change": obs.detected_change,
                "supporting_evidence": obs.supporting_evidence,
                "interpretation_possible_impact": obs.possible_impact,
                "confidence_level": obs.confidence_level,
                "uncertainty": obs.uncertainty,
                "suggested_action": obs.suggested_action,
                "epistemic_note": "Observed facts are separated from commercial interpretation; no future price outcomes are guaranteed.",
            }
        )
        sources.append(
            SourceRef(
                source_type="market_observation",
                source_id=obs.id,
                title=f"{obs.competitor_name}: {obs.detected_change[:80]}",
                excerpt=obs.supporting_evidence,
                provenance=f"{obs.source} ({obs.source_url})",
            )
        )

    return AgentResult(
        agent_id="market_intelligence",
        agent_name="Market Intelligence Agent",
        summary=(
            f"Monitored {len(competitors)} competitor(s), verified {len(observations)} market change observation(s), "
            f"and surfaced {len(alerts)} intelligence alert(s) [local_only={local_only}]."
        ),
        findings=findings,
        sources=sources,
    )
