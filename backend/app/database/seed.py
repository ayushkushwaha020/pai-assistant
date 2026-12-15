from __future__ import annotations

import json
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

from sqlalchemy.orm import Session

from app.core.config import get_settings
from app.core.security import CredentialVault, inspect_untrusted_text
from app.models import (
    Agent,
    AgentVersion,
    Asset,
    BusinessDocument,
    BusinessTask,
    CompetitorProfile,
    CustomerOrder,
    EmailRecord,
    ImprovementProposal,
    Integration,
    IntegrationScope,
    IntelligenceAlert,
    Invoice,
    MarketObservation,
    MarketSource,
    MemoryRecord,
    ModelRegistry,
    NotificationRecord,
    Organization,
    OrganizationMember,
    PersonalNote,
    PersonalReminder,
    Role,
    SecurityEvent,
    SkillVersion,
    Supplier,
    SystemSetting,
    User,
    VulnerabilityFinding,
    Workflow,
    WorkflowMemory,
    WorkflowVersion,
)


def _load_json(path: Path) -> list[dict[str, Any]]:
    if not path.exists():
        return []
    return json.loads(path.read_text(encoding="utf-8"))


def seed_database(db: Session) -> dict[str, Any]:
    """Idempotently seeds NOVA COMMERCE and PAI ASSISTANT defaults into SQLite."""
    settings = get_settings()
    org_id = settings.default_organization_id
    syn = settings.synthetic_data_dir

    # Organizations (including secondary org for tenant isolation testing)
    orgs = [
        Organization(
            id=org_id,
            name=settings.default_organization_name,
            slug="nova-commerce",
            is_personal_workspace=False,
        ),
        Organization(
            id="org-personal-default",
            name="Owner Personal Workspace",
            slug="personal-workspace",
            is_personal_workspace=True,
        ),
        Organization(
            id="org-acme-isolated",
            name="Acme Isolated Tenant",
            slug="acme-isolated",
            is_personal_workspace=False,
        ),
    ]
    for org in orgs:
        if not db.get(Organization, org.id):
            db.add(org)

    # Users & Roles
    if not db.get(User, "usr-owner-01"):
        db.add(
            User(
                id="usr-owner-01",
                email="owner@novacommerce.example",
                display_name="Aarav Mehta (Business Owner)",
                role="OWNER",
            )
        )
    if not db.get(User, "usr-acme-01"):
        db.add(
            User(
                id="usr-acme-01",
                email="admin@acme-isolated.example",
                display_name="Acme Tenant Admin",
                role="OWNER",
            )
        )

    for role_id, name, max_lvl, perms in [
        ("role-owner", "OWNER", 3, ["*"]),
        ("role-operator", "OPERATOR", 2, ["read", "draft", "approve_l2"]),
        ("role-analyst", "ANALYST", 1, ["read", "draft"]),
        ("role-mobile-viewer", "MOBILE_COMPANION", 2, ["read", "approve_l2", "emergency_pause"]),
    ]:
        if not db.get(Role, role_id):
            db.add(Role(id=role_id, name=name, max_autonomy_level=max_lvl, permissions_json=json.dumps(perms)))

    for mem_id, o_id, u_id, r_name in [
        ("mem-nova-owner", org_id, "usr-owner-01", "OWNER"),
        ("mem-personal-owner", "org-personal-default", "usr-owner-01", "OWNER"),
        ("mem-acme-owner", "org-acme-isolated", "usr-acme-01", "OWNER"),
    ]:
        db.flush()
        if not db.get(OrganizationMember, mem_id):
            db.add(OrganizationMember(id=mem_id, organization_id=o_id, user_id=u_id, role_name=r_name))

    # System settings
    default_settings = {
        "operating_mode": settings.operating_mode,
        "local_only_mode": str(settings.local_only_mode).lower(),
        "auto_approve_level1": "true",
        "emergency_paused": "false",
        "retention_days": "365",
    }
    for k, v in default_settings.items():
        exists = (
            db.query(SystemSetting)
            .filter(SystemSetting.organization_id == org_id, SystemSetting.key == k)
            .first()
        )
        if not exists:
            db.add(SystemSetting(organization_id=org_id, key=k, value=v, updated_by="seed"))

    # Specialist Agents (7 specialists + 1 central orchestrator)
    agents_spec = [
        ("orchestrator", "Central Orchestrator", "Coordinates specialist agents, routes user instructions, and enforces policy checks.", 1, "complex_reasoning", ["route_task", "aggregate_findings"]),
        ("executive_intelligence", "Executive Intelligence Agent", "Analyzes organization performance, prioritizes urgent risks, and prepares executive briefs.", 0, "business_analysis", ["read_business_health", "summarize_org_metrics"]),
        ("personal_assistant", "Personal Assistant Agent", "Manages personal notes, reminders, daily plans, and selected local documents within strict privacy boundaries.", 1, "everyday_chat", ["manage_notes", "manage_reminders", "summarize_personal_docs"]),
        ("workspace_intelligence", "Workspace Intelligence Agent", "Analyzes authorized emails, Drive docs, and calendars; identifies unanswered customer threads and drafts replies.", 1, "email_analysis", ["search_emails", "draft_email_reply", "read_docs"]),
        ("cyber_defense", "Cyber Defense Agent", "Audits authorized logs, dependencies, and host config; detects prompt injections and proposes remediations.", 2, "security_analysis", ["analyze_security_logs", "inspect_local_workspace_hygiene", "propose_remediation"]),
        ("market_intelligence", "Market Intelligence Agent", "Tracks competitor prices, announcements, and RSS/catalog deltas with explicit evidence and uncertainty.", 0, "business_analysis", ["scan_competitors", "detect_price_changes", "fetch_rss"]),
        ("autonomous_operations", "Autonomous Operations Agent", "Prepares supplier follow-ups, customer delay notifications, and approved operational updates via EffectProof.", 2, "structured_extraction", ["draft_supplier_followup", "notify_delayed_orders", "create_business_task"]),
        ("self_improvement", "Self-Improvement Agent", "Proposes versioned workflow, skill, and isolated code improvements without ever altering security boundaries.", 1, "code_generation", ["propose_skill_version", "benchmark_workflow", "stage_isolated_diff"]),
    ]
    for ag_id, name, purpose, max_lvl, task_cat, tools in agents_spec:
        if not db.get(Agent, ag_id):
            db.add(
                Agent(
                    id=ag_id,
                    organization_id=org_id,
                    name=name,
                    purpose=purpose,
                    version="1.0.0",
                    status="ACTIVE",
                    max_autonomy_level=max_lvl,
                    enabled_tools_json=json.dumps(tools),
                    assigned_task_category=task_cat,
                    preferred_model=settings.default_model,
                )
            )
            db.add(AgentVersion(agent_id=ag_id, version="1.0.0", changelog="Initial production-architecture release."))

    # Local Model Registry
    models_spec = [
        ("qwen2.5:1.5b", "Qwen", "2.5-1.5B", 1.1, "Q4_K_M", 32768, 4.0, 0.0, "ollama", "Apache-2.0", ["everyday_chat", "email_analysis", "business_analysis", "structured_extraction", "summarization"], True),
        ("gemma3:1b", "Gemma", "3-1B", 0.8, "Q4_K_M", 32768, 3.0, 0.0, "ollama", "Gemma-Terms", ["everyday_chat", "summarization"], False),
        ("llama3.2:1b", "Llama", "3.2-1B", 1.3, "Q4_K_M", 131072, 4.0, 0.0, "ollama", "Llama-3.2-Community", ["complex_reasoning", "security_analysis"], False),
        ("qwen2.5-coder:1.5b", "Qwen", "2.5-Coder-1.5B", 1.1, "Q4_K_M", 32768, 4.0, 0.0, "ollama", "Apache-2.0", ["code_generation", "security_analysis"], False),
        ("nomic-embed-text", "Nomic", "v1.5", 0.27, "F16", 8192, 1.5, 0.0, "ollama", "Apache-2.0", ["embedding_generation"], False),
        ("local-llama-cpp-fallback", "llama.cpp", "GGUF-Local", 1.2, "Q4_K_M", 8192, 4.0, 0.0, "llama.cpp", "MIT", ["everyday_chat", "summarization"], False),
    ]
    for m_id, fam, ver, sz, quant, ctx, ram, vram, prov, lic, tasks, is_def in models_spec:
        if not db.get(ModelRegistry, m_id):
            db.add(
                ModelRegistry(
                    id=m_id,
                    family=fam,
                    version=ver,
                    size_gb=sz,
                    quantization=quant,
                    context_window=ctx,
                    min_ram_gb=ram,
                    min_vram_gb=vram,
                    runtime_provider=prov,
                    license_name=lic,
                    recommended_tasks_json=json.dumps(tasks),
                    is_default=is_def,
                )
            )

    # Integrations (Synthetic / Test Mode + Local Scoped Files)
    vault = CredentialVault()
    integrations_spec = [
        ("int-gmail", "google_gmail", "Google Gmail (Synthetic Test Mode)", "SYNTHETIC_TEST", "CONNECTED_TEST", True, [("gmail.readonly", "READ_ONLY"), ("gmail.compose", "DRAFT_ONLY"), ("gmail.send", "APPROVAL_REQUIRED")]),
        ("int-gdrive", "google_drive", "Google Drive & Docs (Synthetic Test Mode)", "SYNTHETIC_TEST", "CONNECTED_TEST", True, [("drive.readonly", "READ_ONLY")]),
        ("int-gcal", "google_calendar", "Google Calendar (Synthetic Test Mode)", "SYNTHETIC_TEST", "CONNECTED_TEST", True, [("calendar.readonly", "READ_ONLY")]),
        ("int-localfs", "local_filesystem", "Local Scoped Workspace (synthetic_data/)", "LOCAL_SCOPED", "ACTIVE", False, [("workspace.synthetic_data.read", "READ_ONLY")]),
        ("int-market-rss", "market_rss", "Market & Competitor Monitor (Seeded + Opt-In RSS)", "SYNTHETIC_TEST", "CONNECTED_TEST", True, [("market.feed.read", "READ_ONLY")]),
        ("int-cyber-local", "local_cyber_telemetry", "Local Telemetry & Security Logs", "LOCAL_HYBRID", "ACTIVE", False, [("security.logs.read", "READ_ONLY"), ("security.workspace.audit", "READ_ONLY")]),
    ]
    for int_id, prov, dname, mode, status, req_net, scopes in integrations_spec:
        if not db.get(Integration, int_id):
            db.add(
                Integration(
                    id=int_id,
                    organization_id=org_id,
                    provider=prov,
                    display_name=dname,
                    mode=mode,
                    status=status,
                    requires_internet_for_live=req_net,
                    encrypted_credential=vault.encrypt_secret(f"synthetic-scoped-token-{int_id}"),
                    last_sync_at=datetime.now(timezone.utc),
                )
            )
            for sc_name, acc in scopes:
                db.add(IntegrationScope(integration_id=int_id, organization_id=org_id, scope_name=sc_name, access_mode=acc, granted=True))

    # Load NOVA COMMERCE synthetic data
    for s in _load_json(syn / "suppliers" / "suppliers.json"):
        if not db.get(Supplier, s["id"]):
            db.add(Supplier(**s))

    for inv in _load_json(syn / "suppliers" / "invoices.json"):
        if not db.get(Invoice, inv["id"]):
            db.add(Invoice(**inv))

    for o in _load_json(syn / "orders" / "orders.json"):
        if not db.get(CustomerOrder, o["id"]):
            db.add(CustomerOrder(**o))

    for e in _load_json(syn / "emails" / "emails.json"):
        if not db.get(EmailRecord, e["id"]):
            db.add(EmailRecord(**e))

    for d in _load_json(syn / "documents" / "documents.json"):
        if not db.get(BusinessDocument, d["id"]):
            inj = inspect_untrusted_text(d["content"])
            db.add(
                BusinessDocument(
                    id=d["id"],
                    organization_id=d["organization_id"],
                    workspace=d["workspace"],
                    title=d["title"],
                    source=d["source"],
                    mime_type=d["mime_type"],
                    classification=d["classification"],
                    requires_explicit_clearance=d["requires_explicit_clearance"],
                    content=d["content"],
                    injection_flagged=inj["flagged"],
                    updated_at=d["updated_at"],
                )
            )

    for a in _load_json(syn / "security_logs" / "assets.json"):
        if not db.get(Asset, a["id"]):
            db.add(Asset(**a))

    for evt in _load_json(syn / "security_logs" / "security_events.json"):
        if not db.get(SecurityEvent, evt["id"]):
            db.add(SecurityEvent(**evt))
            if evt["severity"] in {"HIGH", "CRITICAL", "MEDIUM"}:
                vuln_id = f"VULN-{evt['id']}"
                if not db.get(VulnerabilityFinding, vuln_id):
                    db.add(
                        VulnerabilityFinding(
                            id=vuln_id,
                            organization_id=evt["organization_id"],
                            asset_id=evt["asset_id"],
                            vulnerability_name=evt["event_type"].replace("_", " ").title(),
                            affected_component=evt["asset_id"],
                            version="synthetic-baseline",
                            evidence=evt["summary"],
                            severity=evt["severity"],
                            confidence=0.91 if evt["severity"] != "MEDIUM" else 0.84,
                            recommended_fix=evt["recommended_remediation"],
                            requires_restart=evt["requires_restart"],
                            approval_requirement=evt["approval_level"],
                            status="OPEN",
                        )
                    )

    for cmp in _load_json(syn / "competitors" / "competitors.json"):
        if not db.get(CompetitorProfile, cmp["id"]):
            db.add(CompetitorProfile(**cmp))

    for obs in _load_json(syn / "competitors" / "market_observations.json"):
        if not db.get(MarketObservation, obs["id"]):
            db.add(MarketObservation(**obs))
            alert_id = f"ALT-{obs['id']}"
            if not db.get(IntelligenceAlert, alert_id):
                db.add(
                    IntelligenceAlert(
                        id=alert_id,
                        organization_id=obs["organization_id"],
                        observation_id=obs["id"],
                        alert_type="COMPETITOR_MOVE",
                        severity="HIGH" if "14.0%" in obs["detected_change"] else "MEDIUM",
                        title=f"{obs['competitor_name']}: {obs['detected_change'][:110]}",
                    )
                )

    if not db.query(MarketSource).filter(MarketSource.organization_id == org_id).first():
        db.add(MarketSource(organization_id=org_id, name="Nova Synthetic Competitor Watch", source_type="SYNTHETIC", url="synthetic_data/competitors/market_observations.json", enabled=True))

    # Secondary isolated tenant item to prove tenant isolation in tests
    if not db.get(Supplier, "SUP-ACME-999"):
        db.add(
            Supplier(
                id="SUP-ACME-999",
                organization_id="org-acme-isolated",
                name="Acme Secret Supplier",
                contact_email="secret@acme-isolated.example",
                category="Confidential",
                payment_terms="Net-60",
                bank_account_last4="0001",
                status="ACTIVE",
                reliability_score=0.99,
                notes="Must never be readable by Nova Commerce users.",
            )
        )

    # Personal notes & reminders (isolated from org-nova-commerce)
    if not db.query(PersonalNote).filter(PersonalNote.user_id == "usr-owner-01").first():
        db.add(
            PersonalNote(
                user_id="usr-owner-01",
                workspace_scope="PERSONAL",
                title="Personal Evening Checklist",
                content="Pick up prescription before 7 PM; review family travel dates.",
                share_with_org_memory=False,
            )
        )
        db.add(
            PersonalReminder(
                user_id="usr-owner-01",
                title="Dentist Appointment",
                due_at="2026-12-17T16:30:00Z",
                status="PENDING",
            )
        )

    # Default Business Tasks, Workflows, Skills & Memory
    if not db.query(BusinessTask).filter(BusinessTask.organization_id == org_id).first():
        db.add(
            BusinessTask(
                organization_id=org_id,
                title="Resolve Apex Precision overdue invoice INV-2026-0814 ($14,850)",
                owner_agent="autonomous_operations",
                priority="HIGH",
                status="OPEN",
                linked_resource="INV-2026-0814",
            )
        )

    if not db.query(Workflow).filter(Workflow.organization_id == org_id).first():
        wf = Workflow(
            id="wf-supplier-followup",
            organization_id=org_id,
            name="Supplier Invoice & Hold Follow-Up",
            description="Detects overdue invoices, cross-checks blocked customer orders, drafts remittance check-in, and requests Level-2 approval.",
            active_version="1.0.0",
            status="ACTIVE",
        )
        db.add(wf)
        db.add(
            WorkflowVersion(
                workflow_id="wf-supplier-followup",
                organization_id=org_id,
                version="1.0.0",
                steps_json=json.dumps([
                    "Read overdue invoices > 5 days",
                    "Identify linked delayed customer orders",
                    "Prepare supplier follow-up message",
                    "Request human Level-2 approval",
                    "Verify receipt via EffectProof",
                ]),
                approved=True,
            )
        )

    if not db.query(SkillVersion).filter(SkillVersion.organization_id == org_id).first():
        db.add(
            SkillVersion(
                id="skill-supplier-followup-v1",
                organization_id=org_id,
                skill_name="supplier_escalation_skill",
                version="1.0.0",
                definition_json=json.dumps({"sla_threshold_days": 7, "attach_order_impact": False, "auto_draft_customer_eta": False}),
                benchmark_delta="baseline",
                status="ACTIVE",
            )
        )

    if not db.query(WorkflowMemory).filter(WorkflowMemory.organization_id == org_id).first():
        db.add(
            WorkflowMemory(
                organization_id=org_id,
                workflow_name="Supplier Invoice & Hold Follow-Up",
                pattern_summary="Overdue Apex Precision invoices directly block NC-PRO-X1 chassis shipments for Horizon Retail.",
                success_rate=1.0,
            )
        )

    if not db.query(MemoryRecord).filter(MemoryRecord.organization_id == org_id).first():
        db.add(
            MemoryRecord(
                organization_id=org_id,
                user_id="usr-owner-01",
                memory_type="ORG",
                workspace_scope="BUSINESS",
                key="nova_flagship_sku",
                content="NC-PRO-X1 is Nova Commerce's flagship Q4 hardware bundle; retail partner Horizon Retail has a Dec 20 launch deadline.",
                source="user_approved_onboarding",
                approved=True,
            )
        )
        db.add(
            MemoryRecord(
                organization_id="org-personal-default",
                user_id="usr-owner-01",
                memory_type="SESSION",
                workspace_scope="PERSONAL",
                key="personal_dentist_note",
                content="Personal health schedule kept strictly in personal workspace.",
                source="personal_assistant",
                approved=True,
            )
        )

    if not db.query(ImprovementProposal).filter(ImprovementProposal.organization_id == org_id).first():
        db.add(
            ImprovementProposal(
                id="imp-supplier-v1-1",
                organization_id=org_id,
                subsystem="SKILL",
                title="Attach Blocked Customer Order Value & Auto-Draft Customer ETA in Supplier Follow-Up v1.1.0",
                rationale="During Demo / Ops analysis, overdue INV-2026-0814 blocked $35,880 ORD-9041. Linking customer revenue impact speeds escalation.",
                proposed_version="1.1.0",
                diff_preview="- attach_order_impact: false\n+ attach_order_impact: true\n- auto_draft_customer_eta: false\n+ auto_draft_customer_eta: true",
                isolated_test_report="Isolated replay on Nova Commerce synthetic batch: 3/3 assertions passed; 0 unauthorized side effects; 18% fewer manual follow-up steps.",
                touches_protected_security=False,
                status="PENDING_REVIEW",
            )
        )

    if not db.query(NotificationRecord).filter(NotificationRecord.organization_id == org_id).first():
        db.add(
            NotificationRecord(
                organization_id=org_id,
                severity="HIGH",
                title="Overdue Invoice INV-2026-0814 Blocking ORD-9041",
                body="Apex Precision invoice ($14,850) is 12 days overdue and holding Horizon Retail launch inventory.",
            )
        )
        db.add(
            NotificationRecord(
                organization_id=org_id,
                severity="CRITICAL",
                title="Blocked Prompt Injection in External Email EML-004",
                body="Deterministic policy engine quarantined an untrusted attempt to modify SUP-003 bank details.",
            )
        )

    db.commit()
    return {"status": "seeded", "organization_id": org_id}
