from __future__ import annotations

import asyncio
import base64
import json
import os
import re
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

import httpx
from sqlalchemy.orm import Session

from app.core.config import PROJECT_ROOT
from app.core.security import CredentialVault
from app.integrations.github_client import get_github_status, is_sensitive_repo_file
from app.local_ai.router import generate_local_response
from app.models import SystemSetting


WORKSPACE_PARENT = PROJECT_ROOT.parent  # e.g. F:\anti gravity

UNSAFE_CODE_PATTERNS: list[tuple[re.Pattern[str], str, str, str]] = [
    (re.compile(r"\beval\s*\("), "high", "Avoid dynamic eval() execution; use safe parsing.", "security"),
    (re.compile(r"shell\s*=\s*True"), "high", "Subprocess uses shell=True; pass explicit argument list instead.", "security"),
    (re.compile(r"dangerouslySetInnerHTML"), "medium", "Verify HTML sanitization before using dangerouslySetInnerHTML.", "security"),
    (re.compile(r"allow_origins\s*=\s*\[\s*['\"]\*['\"]\s*\]"), "medium", "Wildcard CORS allow_origins=['*']; restrict to trusted origins.", "security"),
    (re.compile(r"except\s*:\s*$|except\s+Exception\s*:\s*pass", re.MULTILINE), "low", "Broad bare/swallowed exception; log or propagate contextual error.", "architecture"),
]


def discover_local_projects(limit: int = 30) -> list[dict[str, Any]]:
    """Discovers sibling developer projects under the workspace parent (e.g. F:\\anti gravity\\)."""
    if not WORKSPACE_PARENT.exists():
        return []
    projects: list[dict[str, Any]] = []
    for entry in sorted(WORKSPACE_PARENT.iterdir(), key=lambda p: p.name.lower()):
        if not entry.is_dir() or entry.name.startswith("."):
            continue
        has_git = (entry / ".git").exists()
        manifests = [
            m
            for m in ["package.json", "requirements.txt", "pyproject.toml", "pubspec.yaml", "Cargo.toml", "Dockerfile"]
            if (entry / m).exists()
        ]
        if not has_git and not manifests and not (entry / "README.md").exists():
            continue
        projects.append(
            {
                "id": f"local:{entry.name}",
                "name": entry.name,
                "source": "LOCAL_WORKSPACE",
                "local_path": str(entry),
                "has_git": has_git,
                "manifests": manifests,
                "has_readme": (entry / "README.md").exists() or (entry / "agent.md").exists(),
                "has_tests": (entry / "tests").exists() or (entry / "test").exists() or (entry / "backend" / "app" / "tests").exists(),
                "has_ci": (entry / ".github" / "workflows").exists(),
            }
        )
        if len(projects) >= limit:
            break
    return projects


def get_portfolio_overview(db: Session, organization_id: str) -> dict[str, Any]:
    gh = get_github_status(db, organization_id)
    local_projects = discover_local_projects()
    reviews_row = (
        db.query(SystemSetting)
        .filter(SystemSetting.organization_id == organization_id, SystemSetting.key == "pr_copilot_reviews_json")
        .first()
    )
    reviews: dict[str, Any] = {}
    if reviews_row:
        try:
            reviews = json.loads(reviews_row.value)
        except Exception:
            reviews = {}

    return {
        "github_connected": gh["connected"],
        "github_username": (gh.get("connection") or {}).get("github_username"),
        "github_repos": gh.get("repos", []),
        "local_projects": local_projects,
        "reviews": reviews,
    }


def _grade_from_score(score: int) -> str:
    if score >= 90:
        return "A+"
    if score >= 80:
        return "A"
    if score >= 70:
        return "B"
    if score >= 55:
        return "C"
    if score >= 40:
        return "D"
    return "F"


def _scan_local_directory_for_copilot(path: Path) -> dict[str, Any]:
    top_names = [p.name for p in path.iterdir()] if path.exists() else []
    sensitive = [n for n in top_names if is_sensitive_repo_file(n)]
    has_readme = any(n.lower() in {"readme.md", "agent.md", "agents.md"} for n in top_names)
    has_license = any(n.lower().startswith("license") for n in top_names)
    has_env_example = ".env.example" in top_names
    has_gitignore = ".gitignore" in top_names
    has_security_md = any(n.upper() == "SECURITY.MD" for n in top_names)
    has_ci = (path / ".github" / "workflows").exists()

    code_files: list[Path] = []
    has_tests = False
    for root, dirs, files in os.walk(path):
        dirs[:] = [d for d in dirs if d not in {".git", "node_modules", ".venv", "__pycache__", "dist", "build", ".dart_tool", ".serverpod"}]
        rel_root = Path(root).relative_to(path)
        if any(part.lower() in {"test", "tests"} for part in rel_root.parts):
            has_tests = True
        for f in files:
            if ".test." in f or f.startswith("test_") or f.endswith("_test.dart"):
                has_tests = True
            if f.endswith((".py", ".ts", ".tsx", ".js", ".dart", ".rs")) and len(code_files) < 12:
                code_files.append(Path(root) / f)

    findings: list[dict[str, Any]] = []
    sampled_snippets: list[str] = []
    for cf in code_files:
        try:
            text = cf.read_text(encoding="utf-8", errors="ignore")
        except Exception:
            continue
        rel = str(cf.relative_to(path)).replace("\\", "/")
        lines = text.splitlines()
        sampled_snippets.append(f"--- {rel} ---\n" + "\n".join(lines[:45]))
        for idx, line in enumerate(lines[:250], start=1):
            for rx, sev, msg, agent in UNSAFE_CODE_PATTERNS:
                if rx.search(line):
                    findings.append(
                        {
                            "agent": agent,
                            "file": rel,
                            "line": idx,
                            "severity": sev,
                            "message": msg,
                            "fix": "Refactor line cleanly per OWASP & engineering standards.",
                        }
                    )
                    if len(findings) >= 12:
                        break
            if len(findings) >= 12:
                break

    if sensitive:
        findings.insert(
            0,
            {
                "agent": "security",
                "file": sensitive[0],
                "line": 1,
                "severity": "critical",
                "message": f"Sensitive file(s) present in project root: {', '.join(sensitive)}",
                "fix": "Move secrets into DPAPI/environment store and ensure .gitignore excludes them.",
            },
        )

    return {
        "name": path.name,
        "full_name": str(path),
        "top_names": top_names,
        "sensitive": sensitive,
        "has_readme": has_readme,
        "has_license": has_license,
        "has_env_example": has_env_example,
        "has_gitignore": has_gitignore,
        "has_security_md": has_security_md,
        "has_ci": has_ci,
        "has_tests": has_tests,
        "code_file_count": len(code_files),
        "findings": findings,
        "code_context": "\n".join(sampled_snippets)[:3500],
        "open_issues": 0,
        "open_prs": 0,
        "ci_status": "CONFIGURED" if has_ci else "NONE",
        "branch_protected": False,
        "dependabot_alerts": 0,
        "recent_activity_days": 1,
    }


async def _scan_github_repo_for_copilot(
    repo_meta: dict[str, Any], token: str | None, http_client: httpx.AsyncClient
) -> dict[str, Any]:
    full_name = str(repo_meta.get("full_name") or "")
    headers = {"User-Agent": "PAI-PR-CoPilot/2.0", "Accept": "application/vnd.github+json"}
    if token:
        headers["Authorization"] = f"Bearer {token}"

    contents_r, wf_r = await asyncio.gather(
        http_client.get(f"https://api.github.com/repos/{full_name}/contents/", headers=headers),
        http_client.get(f"https://api.github.com/repos/{full_name}/contents/.github/workflows", headers=headers),
    )
    top_names: list[str] = []
    if contents_r.status_code == 200 and isinstance(contents_r.json(), list):
        top_names = [str(x.get("name") or "") for x in contents_r.json() if isinstance(x, dict)]

    lower_set = {n.lower() for n in top_names}
    sensitive = [n for n in top_names if is_sensitive_repo_file(n)]
    has_readme = any(n in lower_set for n in ["readme.md", "agent.md", "agents.md"])
    has_license = any(n.startswith("license") for n in lower_set)
    has_env_example = ".env.example" in lower_set
    has_gitignore = ".gitignore" in lower_set
    has_security_md = "security.md" in lower_set
    has_ci = wf_r.status_code == 200 and isinstance(wf_r.json(), list) and len(wf_r.json()) > 0
    has_tests = any(n in lower_set for n in ["tests", "test", "__tests__"])

    # Sample up to 2 source files at root/src for lightweight PR-CoPilot static + LLM inspection
    sampled_snippets: list[str] = []
    findings: list[dict[str, Any]] = []
    sample_candidates = [
        n for n in top_names if n.endswith((".py", ".ts", ".tsx", ".js", ".dart")) or n in {"main.py", "app.py"}
    ][:2]
    for cand in sample_candidates:
        fr = await http_client.get(f"https://api.github.com/repos/{full_name}/contents/{cand}", headers=headers)
        if fr.status_code == 200 and isinstance(fr.json(), dict) and fr.json().get("content"):
            text = base64.b64decode(fr.json()["content"]).decode("utf-8", "ignore")
            lines = text.splitlines()
            sampled_snippets.append(f"--- {cand} ---\n" + "\n".join(lines[:45]))
            for idx, line in enumerate(lines[:200], start=1):
                for rx, sev, msg, agent in UNSAFE_CODE_PATTERNS:
                    if rx.search(line):
                        findings.append(
                            {
                                "agent": agent,
                                "file": cand,
                                "line": idx,
                                "severity": sev,
                                "message": msg,
                                "fix": "Refactor line cleanly per OWASP & engineering standards.",
                            }
                        )

    ci_status = str(repo_meta.get("latest_ci_status") or ("CONFIGURED" if has_ci else "NONE"))
    branch_protected = bool(repo_meta.get("branch_protected"))
    dep_alerts = int(repo_meta.get("dependabot_open_count") or 0)
    if repo_meta.get("exposed_sensitive_files"):
        for sf in str(repo_meta["exposed_sensitive_files"]).split(","):
            if sf.strip() and sf.strip() not in sensitive:
                sensitive.append(sf.strip())

    if sensitive:
        findings.insert(
            0,
            {
                "agent": "security",
                "file": sensitive[0],
                "line": 1,
                "severity": "critical",
                "message": f"Sensitive file(s) committed at repo root: {', '.join(sensitive)}",
                "fix": "Remove sensitive files from git tracking and rotate keys.",
            },
        )
    if not branch_protected:
        findings.append(
            {
                "agent": "security",
                "file": str(repo_meta.get("default_branch") or "main"),
                "line": 1,
                "severity": "medium",
                "message": "Default branch lacks protection rules (force-push / direct push risk).",
                "fix": "Enable PR review & status check requirements on default branch.",
            }
        )
    if ci_status == "FAILURE":
        findings.append(
            {
                "agent": "performance",
                "file": ".github/workflows",
                "line": 1,
                "severity": "high",
                "message": "Latest GitHub Actions CI workflow failed.",
                "fix": "Inspect failing CI logs and fix broken tests or build steps.",
            }
        )
    if not has_tests:
        findings.append(
            {
                "agent": "architecture",
                "file": "tests/",
                "line": 1,
                "severity": "medium",
                "message": "No top-level tests/ directory detected.",
                "fix": "Add automated unit/integration tests and run them in CI.",
            }
        )

    return {
        "name": str(repo_meta.get("name") or full_name),
        "full_name": full_name,
        "top_names": top_names,
        "sensitive": sensitive,
        "has_readme": has_readme,
        "has_license": has_license,
        "has_env_example": has_env_example,
        "has_gitignore": has_gitignore,
        "has_security_md": has_security_md or bool(repo_meta.get("has_security_policy")),
        "has_ci": has_ci,
        "has_tests": has_tests,
        "code_file_count": len(top_names),
        "findings": findings,
        "code_context": "\n".join(sampled_snippets)[:3500],
        "open_issues": int(repo_meta.get("open_issues_count") or 0),
        "open_prs": int(repo_meta.get("open_prs_count") or 0),
        "ci_status": ci_status,
        "branch_protected": branch_protected,
        "dependabot_alerts": dep_alerts,
        "recent_activity_days": 7,
    }


def _compute_multifactor_rating(meta: dict[str, Any]) -> dict[str, Any]:
    # 1. Security (0..25)
    sec = 25
    if meta["sensitive"]:
        sec -= 14
    if meta["dependabot_alerts"] > 0:
        sec -= 6
    if not meta["branch_protected"]:
        sec -= 4
    if not meta["has_security_md"]:
        sec -= 2
    sec_findings = [f for f in meta["findings"] if f["agent"] == "security" and f["severity"] in {"critical", "high"}]
    sec -= min(6, len(sec_findings) * 2)
    sec = max(0, sec)

    # 2. Architecture (0..20)
    arch = 12
    if meta["has_gitignore"]:
        arch += 3
    if meta["has_env_example"]:
        arch += 3
    if meta["code_file_count"] >= 3:
        arch += 2
    arch = min(20, max(0, arch))

    # 3. Quality & CI (0..20)
    qual = 6
    if meta["has_tests"]:
        qual += 7
    if meta["has_ci"]:
        qual += 4
    if meta["ci_status"] == "SUCCESS":
        qual += 3
    elif meta["ci_status"] == "FAILURE":
        qual -= 4
    qual = min(20, max(0, qual))

    # 4. Documentation (0..15)
    docs = 4
    if meta["has_readme"]:
        docs += 8
    if meta["has_license"]:
        docs += 3
    docs = min(15, max(0, docs))

    # 5. PR & Issue Governance (0..10)
    gov = 10
    if meta["open_prs"] > 5:
        gov -= 3
    if meta["open_issues"] > 15:
        gov -= 4
    gov = max(0, gov)

    # 6. Velocity (0..10)
    vel = 9 if meta["recent_activity_days"] <= 14 else 6

    total = sec + arch + qual + docs + gov + vel
    suggestions: list[str] = []
    if meta["sensitive"]:
        suggestions.append(f"CRITICAL: Remove exposed file(s) {', '.join(meta['sensitive'])} and rotate keys.")
    if not meta["has_tests"]:
        suggestions.append("Add automated test suite (pytest / Vitest / flutter test) under tests/.")
    if not meta["has_ci"]:
        suggestions.append("Add GitHub Actions CI workflow under .github/workflows/ to gate PR merges.")
    elif meta["ci_status"] == "FAILURE":
        suggestions.append("Fix failing GitHub Actions CI workflow before merging changes.")
    if not meta["branch_protected"]:
        suggestions.append("Enable branch protection requiring PR reviews & CI checks on default branch.")
    if not meta["has_security_md"]:
        suggestions.append("Add SECURITY.md vulnerability disclosure policy.")
    if not meta["has_readme"]:
        suggestions.append("Add clear README.md with setup, architecture, and run commands.")
    if not meta["has_env_example"]:
        suggestions.append("Add .env.example documenting required environment variables cleanly.")

    return {
        "total_score": total,
        "grade": _grade_from_score(total),
        "factors": {
            "security": {"score": sec, "max": 25},
            "architecture": {"score": arch, "max": 20},
            "quality_ci": {"score": qual, "max": 20},
            "documentation": {"score": docs, "max": 15},
            "governance": {"score": gov, "max": 10},
            "velocity": {"score": vel, "max": 10},
        },
        "suggestions": suggestions,
    }


async def run_pr_copilot_review(
    db: Session,
    *,
    organization_id: str,
    target_id: str | None = None,
    use_local_llm: bool = True,
    max_repos: int = 8,
    http_client: httpx.AsyncClient | None = None,
) -> dict[str, Any]:
    """Runs PR-CoPilot multi-agent review (Security, Quality/Performance, Architecture) and 6-factor scoring."""
    gh_status = get_github_status(db, organization_id)
    gh_repos = gh_status.get("repos", [])
    local_projects = discover_local_projects()

    pat: str | None = None
    pat_row = (
        db.query(SystemSetting)
        .filter(SystemSetting.organization_id == organization_id, SystemSetting.key == "github_pat_enc")
        .first()
    )
    if pat_row:
        try:
            pat = CredentialVault().decrypt_secret(pat_row.value)
        except Exception:
            pat = None

    targets: list[tuple[str, Any]] = []
    if target_id:
        for lp in local_projects:
            if lp["id"] == target_id or lp["name"] == target_id:
                targets.append(("LOCAL", lp))
                break
        if not targets:
            for gr in gh_repos:
                if gr["full_name"] == target_id or gr["name"] == target_id:
                    targets.append(("GITHUB", gr))
                    break
        if not targets:
            raise ValueError(f"Repository/project '{target_id}' not found in GitHub or local workspace.")
    else:
        for gr in gh_repos[:max_repos]:
            targets.append(("GITHUB", gr))
        for lp in local_projects[:max_repos]:
            # Avoid duplicate local review if same name wasn't requested explicitly; keep both clearly tagged!
            targets.append(("LOCAL", lp))

    owns = http_client is None
    client = http_client or httpx.AsyncClient(timeout=12.0)
    reviewed: list[dict[str, Any]] = []
    now_iso = datetime.now(timezone.utc).isoformat()

    try:
        for kind, item in targets:
            if kind == "LOCAL":
                meta = _scan_local_directory_for_copilot(Path(item["local_path"]))
                item_id = item["id"]
            else:
                meta = await _scan_github_repo_for_copilot(item, pat, client)
                item_id = item["full_name"]

            rating = _compute_multifactor_rating(meta)
            llm_summary = None
            if use_local_llm and meta["code_context"]:
                prompt = (
                    f"Act as PR-CoPilot (Security, Performance, Architecture reviewers) for repo {meta['full_name']}.\n"
                    f"Facts: has_tests={meta['has_tests']}, has_ci={meta['has_ci']}, branch_protected={meta['branch_protected']}, "
                    f"sensitive={meta['sensitive']}, findings_count={len(meta['findings'])}.\n"
                    f"Sampled code:\n{meta['code_context'][:1400]}\n\n"
                    "In 3 concise bullet points (Security, Performance, Architecture), suggest top improvements based ONLY on observed facts."
                )
                ai_res = await generate_local_response(db, organization_id=organization_id, task_type="code_generation", prompt=prompt)
                if ai_res.get("ok"):
                    llm_summary = ai_res.get("response")

            reviewed.append(
                {
                    "id": item_id,
                    "kind": kind,
                    "name": meta["name"],
                    "full_name": meta["full_name"],
                    "total_score": rating["total_score"],
                    "grade": rating["grade"],
                    "factors": rating["factors"],
                    "findings": meta["findings"],
                    "suggestions": rating["suggestions"],
                    "ai_copilot_notes": llm_summary,
                    "reviewed_at": now_iso,
                }
            )
    finally:
        if owns:
            await client.aclose()

    # Merge into persisted review cache cleanly
    cache_row = (
        db.query(SystemSetting)
        .filter(SystemSetting.organization_id == organization_id, SystemSetting.key == "pr_copilot_reviews_json")
        .first()
    )
    existing_map: dict[str, Any] = {}
    if cache_row:
        try:
            existing_map = json.loads(cache_row.value)
        except Exception:
            existing_map = {}

    for rv in reviewed:
        existing_map[rv["id"]] = rv

    raw_json = json.dumps(existing_map)
    if cache_row:
        cache_row.value = raw_json
        cache_row.updated_by = "pr_copilot"
    else:
        db.add(
            SystemSetting(
                organization_id=organization_id,
                key="pr_copilot_reviews_json",
                value=raw_json,
                updated_by="pr_copilot",
            )
        )
    db.commit()

    return {"reviewed_count": len(reviewed), "reviews": reviewed}
