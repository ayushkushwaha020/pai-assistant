from __future__ import annotations

import asyncio
import json
import re
from datetime import datetime, timezone
from typing import Any

import httpx
from sqlalchemy.orm import Session

from app.core.security import CredentialVault
from app.models import Asset, Integration, IntegrationScope, SecurityEvent, SystemSetting, VulnerabilityFinding


USERNAME_RE = re.compile(r"^[A-Za-z0-9-]{1,39}$")


def is_sensitive_repo_file(file_name: str) -> bool:
    lower = file_name.strip().lower()
    if lower.endswith((".example", ".sample", ".template")):
        return False
    if lower in {
        ".env",
        ".env.local",
        ".env.production",
        ".env.development",
        "passwords.yaml",
        "id_rsa",
        "id_ed25519",
        "vault.key",
        "firebase_service_account_key.json",
        "google_client_secret.json",
    }:
        return True
    if lower.endswith((".pem", ".p12", ".pfx")):
        return True
    return "service_account" in lower and lower.endswith(".json")


def _mask_token(token: str) -> str:
    t = token.strip()
    if not t:
        return "public-only"
    if len(t) <= 8:
        return "****"
    return f"{t[:4]}...{t[-4:]}"


def _upsert_setting(db: Session, org_id: str, key: str, value: str, updated_by: str = "owner") -> None:
    row = (
        db.query(SystemSetting)
        .filter(SystemSetting.organization_id == org_id, SystemSetting.key == key)
        .first()
    )
    if row:
        row.value = value
        row.updated_by = updated_by
    else:
        db.add(SystemSetting(organization_id=org_id, key=key, value=value, updated_by=updated_by))


def get_github_status(db: Session, organization_id: str) -> dict[str, Any]:
    row = (
        db.query(SystemSetting)
        .filter(SystemSetting.organization_id == organization_id, SystemSetting.key == "github_connection_json")
        .first()
    )
    if not row:
        return {"connected": False, "connection": None, "repos": []}
    try:
        data = json.loads(row.value)
        return {"connected": True, "connection": data.get("connection"), "repos": data.get("repos", [])}
    except Exception:
        return {"connected": False, "connection": None, "repos": []}


async def _gh_get(client: httpx.AsyncClient, path: str, token: str | None = None) -> tuple[int, Any]:
    headers = {
        "User-Agent": "PAI-ASSISTANT-Desktop/2.0",
        "Accept": "application/vnd.github+json",
        "X-GitHub-Api-Version": "2022-11-28",
    }
    if token:
        headers["Authorization"] = f"Bearer {token}"
    resp = await client.get(f"https://api.github.com{path}", headers=headers)
    try:
        body = resp.json()
    except Exception:
        body = resp.text
    return resp.status_code, body


async def connect_and_sync_github(
    db: Session,
    *,
    organization_id: str,
    github_username: str = "",
    personal_access_token: str | None = None,
    updated_by: str = "owner",
    http_client: httpx.AsyncClient | None = None,
) -> dict[str, Any]:
    vault = CredentialVault()
    pat = (personal_access_token or "").strip()

    if not pat:
        pat_row = (
            db.query(SystemSetting)
            .filter(SystemSetting.organization_id == organization_id, SystemSetting.key == "github_pat_enc")
            .first()
        )
        if pat_row:
            pat = vault.decrypt_secret(pat_row.value)

    username = github_username.strip()
    if not username and not pat:
        raise ValueError("Provide a GitHub username or a Personal Access Token.")
    if username and not USERNAME_RE.match(username):
        raise ValueError("Invalid GitHub username format.")

    owns_client = http_client is None
    client = http_client or httpx.AsyncClient(timeout=12.0)
    try:
        if pat:
            st, body = await _gh_get(client, "/user", pat)
            if st == 401:
                raise PermissionError("GitHub Personal Access Token rejected (401 Unauthorized).")
            if st == 200 and isinstance(body, dict) and not username:
                username = str(body.get("login") or "").strip()

        repos_path = (
            "/user/repos?per_page=30&sort=updated&affiliation=owner,collaborator"
            if pat
            else f"/users/{username}/repos?per_page=30&sort=updated"
        )
        st, raw_repos = await _gh_get(client, repos_path, pat or None)
        if st == 404:
            raise ValueError(f"GitHub user '{username}' not found.")
        if st != 200 or not isinstance(raw_repos, list):
            msg = raw_repos.get("message", f"HTTP {st}") if isinstance(raw_repos, dict) else f"HTTP {st}"
            raise RuntimeError(f"GitHub API error: {msg}")

        now_iso = datetime.now(timezone.utc).isoformat()
        repos_out: list[dict[str, Any]] = []
        gh_events: list[SecurityEvent] = []
        gh_vulns: list[VulnerabilityFinding] = []

        async def inspect_repo(repo: dict[str, Any]) -> dict[str, Any]:
            full_name = str(repo.get("full_name") or "")
            default_branch = str(repo.get("default_branch") or "main")
            tasks = [
                _gh_get(client, f"/repos/{full_name}/commits?per_page=1", pat or None),
                _gh_get(client, f"/repos/{full_name}/pulls?state=open&per_page=10", pat or None),
                _gh_get(client, f"/repos/{full_name}/actions/runs?per_page=1", pat or None),
                _gh_get(client, f"/repos/{full_name}/contents/", pat or None),
                _gh_get(client, f"/repos/{full_name}/branches/{default_branch}", pat or None),
            ]
            if pat:
                tasks.append(_gh_get(client, f"/repos/{full_name}/dependabot/alerts?state=open&per_page=10", pat))
                tasks.append(_gh_get(client, f"/repos/{full_name}/secret-scanning/alerts?state=open&per_page=10", pat))

            res = await asyncio.gather(*tasks)
            commits_st, commits_b = res[0]
            pulls_st, pulls_b = res[1]
            runs_st, runs_b = res[2]
            cont_st, cont_b = res[3]
            br_st, br_b = res[4]
            dep_st, dep_b = res[5] if pat else (404, None)
            sec_st, sec_b = res[6] if pat else (404, None)

            commit_sha = ""
            commit_msg = "No commits found"
            if commits_st == 200 and isinstance(commits_b, list) and commits_b:
                c = commits_b[0]
                commit_sha = str(c.get("sha") or "")[:7]
                commit_msg = str((c.get("commit") or {}).get("message") or "").splitlines()[0].strip()

            open_prs = len(pulls_b) if pulls_st == 200 and isinstance(pulls_b, list) else 0
            raw_issues = int(repo.get("open_issues_count") or 0)
            open_issues = max(0, raw_issues - open_prs)

            ci_status = "NONE"
            if runs_st == 200 and isinstance(runs_b, dict):
                wruns = runs_b.get("workflow_runs") or []
                if wruns:
                    conc = str(wruns[0].get("conclusion") or "").upper()
                    status = str(wruns[0].get("status") or "").upper()
                    if conc == "SUCCESS":
                        ci_status = "SUCCESS"
                    elif conc in {"FAILURE", "TIMED_OUT"}:
                        ci_status = "FAILURE"
                    elif status in {"IN_PROGRESS", "QUEUED"}:
                        ci_status = "IN_PROGRESS"

            sensitive_files: list[str] = []
            has_sec_policy = False
            if cont_st == 200 and isinstance(cont_b, list):
                for entry in cont_b:
                    if not isinstance(entry, dict):
                        continue
                    fname = str(entry.get("name") or "")
                    if fname.upper() == "SECURITY.MD":
                        has_sec_policy = True
                    if is_sensitive_repo_file(fname):
                        sensitive_files.append(fname)

            branch_protected = bool(br_b.get("protected")) if br_st == 200 and isinstance(br_b, dict) else False
            dep_count = len(dep_b) if dep_st == 200 and isinstance(dep_b, list) else 0
            sec_count = len(sec_b) if sec_st == 200 and isinstance(sec_b, list) else 0

            score = 100
            tags: list[str] = []
            safe_slug = full_name.replace("/", "_")

            if sensitive_files:
                score -= 35
                tags.append(f"Exposed: {', '.join(sensitive_files)}")
                gh_vulns.append(
                    VulnerabilityFinding(
                        id=f"GH-VULN-SENS-{safe_slug}",
                        organization_id=organization_id,
                        asset_id="AST-GITHUB",
                        vulnerability_name=f"Sensitive file exposure in {full_name}",
                        affected_component=full_name,
                        version=default_branch,
                        evidence=f"Root directory contains: {', '.join(sensitive_files)}",
                        severity="CRITICAL",
                        confidence=0.98,
                        recommended_fix="Remove secrets from git history, rotate keys, and update .gitignore.",
                        requires_restart=False,
                        approval_requirement="LEVEL_2",
                        status="OPEN",
                    )
                )
            if sec_count > 0:
                score -= 25
                tags.append(f"{sec_count} secret alert(s)")
            if dep_count > 0:
                score -= 15
                tags.append(f"{dep_count} Dependabot alert(s)")
                gh_vulns.append(
                    VulnerabilityFinding(
                        id=f"GH-VULN-DEP-{safe_slug}",
                        organization_id=organization_id,
                        asset_id="AST-GITHUB",
                        vulnerability_name=f"Open Dependabot alerts in {full_name}",
                        affected_component=full_name,
                        version=default_branch,
                        evidence=f"{dep_count} open Dependabot vulnerability alert(s) reported by GitHub API.",
                        severity="HIGH",
                        confidence=0.95,
                        recommended_fix="Merge or apply Dependabot dependency security updates.",
                        requires_restart=False,
                        approval_requirement="LEVEL_2",
                        status="OPEN",
                    )
                )
            if not branch_protected:
                score -= 15
                tags.append(f"Unprotected {default_branch}")
            if ci_status == "FAILURE":
                score -= 10
                tags.append("CI failing")
                gh_events.append(
                    SecurityEvent(
                        id=f"GH-EVT-CI-{safe_slug}",
                        organization_id=organization_id,
                        asset_id="AST-GITHUB",
                        event_type="GITHUB_CI_FAILURE",
                        severity="MEDIUM",
                        source="github_api",
                        source_ip="api.github.com",
                        timestamp=now_iso,
                        actor=username,
                        summary=f"{full_name} latest GitHub Actions workflow failed.",
                        recommended_remediation="Review failing GitHub Actions run logs.",
                        requires_restart=False,
                        approval_level="LEVEL_0",
                    )
                )
            if not has_sec_policy:
                score -= 5
                tags.append("No SECURITY.md")

            score = max(0, score)
            return {
                "full_name": full_name,
                "name": str(repo.get("name") or full_name),
                "is_private": bool(repo.get("private")),
                "default_branch": default_branch,
                "primary_language": str(repo.get("language") or "Unknown"),
                "stars_count": int(repo.get("stargazers_count") or 0),
                "open_issues_count": open_issues,
                "open_prs_count": open_prs,
                "latest_commit_sha": commit_sha,
                "latest_commit_message": commit_msg,
                "latest_ci_status": ci_status,
                "branch_protected": branch_protected,
                "has_security_policy": has_sec_policy,
                "dependabot_open_count": dep_count,
                "secret_alert_count": sec_count,
                "exposed_sensitive_files": ", ".join(sensitive_files),
                "security_score": score,
                "security_summary": " • ".join(tags) if tags else "Clean baseline",
                "html_url": str(repo.get("html_url") or ""),
            }

        deep_targets = [r for r in raw_repos if isinstance(r, dict)][:12]
        for i in range(0, len(deep_targets), 4):
            batch = await asyncio.gather(*(inspect_repo(r) for r in deep_targets[i : i + 4]))
            repos_out.extend(batch)

        conn_summary = {
            "github_username": username,
            "has_token": bool(pat),
            "token_preview": _mask_token(pat),
            "repo_count": len(repos_out),
            "public_repo_count": sum(1 for r in repos_out if not r["is_private"]),
            "private_repo_count": sum(1 for r in repos_out if r["is_private"]),
            "total_open_issues": sum(r["open_issues_count"] for r in repos_out),
            "total_open_prs": sum(r["open_prs_count"] for r in repos_out),
            "failing_ci_count": sum(1 for r in repos_out if r["latest_ci_status"] == "FAILURE"),
            "security_findings_count": len(gh_vulns) + len(gh_events),
            "last_synced_at_iso": now_iso,
        }

        if pat:
            _upsert_setting(db, organization_id, "github_pat_enc", vault.encrypt_secret(pat), updated_by)
        _upsert_setting(
            db,
            organization_id,
            "github_connection_json",
            json.dumps({"connection": conn_summary, "repos": repos_out}),
            updated_by,
        )

        # Ensure GitHub Asset + Integration record exist cleanly
        if not db.get(Asset, "AST-GITHUB"):
            db.add(
                Asset(
                    id="AST-GITHUB",
                    organization_id=organization_id,
                    name=f"GitHub (@{username})",
                    asset_type="CODE_REPOSITORY_HOST",
                    component="github.com",
                    version="REST v2022-11-28",
                    exposure="EXTERNAL_API",
                    status="MONITORED",
                )
            )
        intg = (
            db.query(Integration)
            .filter(Integration.organization_id == organization_id, Integration.provider == "github")
            .first()
        )
        if not intg:
            intg = Integration(
                id=f"int-github-{organization_id}",
                organization_id=organization_id,
                provider="github",
                display_name=f"GitHub (@{username})",
                mode="LIVE_API",
                status="CONNECTED",
                requires_internet_for_live=True,
                encrypted_credential="dpapi-sealed" if pat else None,
                last_sync_at=datetime.now(timezone.utc),
            )
            db.add(intg)
            db.flush()
            db.add(
                IntegrationScope(
                    integration_id=intg.id,
                    organization_id=organization_id,
                    scope_name="repo.metadata_and_security.read",
                    access_mode="READ",
                    granted=True,
                )
            )
        else:
            intg.display_name = f"GitHub (@{username})"
            intg.status = "CONNECTED"
            intg.encrypted_credential = "dpapi-sealed" if pat else intg.encrypted_credential
            intg.last_sync_at = datetime.now(timezone.utc)

        # Replace previous GitHub findings/events cleanly
        db.query(VulnerabilityFinding).filter(
            VulnerabilityFinding.organization_id == organization_id,
            VulnerabilityFinding.id.like("GH-VULN-%"),
        ).delete(synchronize_session=False)
        db.query(SecurityEvent).filter(
            SecurityEvent.organization_id == organization_id,
            SecurityEvent.id.like("GH-EVT-%"),
        ).delete(synchronize_session=False)

        for v in gh_vulns:
            db.add(v)
        for ev in gh_events:
            db.add(ev)

        db.commit()
        return {"connected": True, "connection": conn_summary, "repos": repos_out}
    finally:
        if owns_client:
            await client.aclose()


def disconnect_github(db: Session, organization_id: str) -> dict[str, Any]:
    db.query(SystemSetting).filter(
        SystemSetting.organization_id == organization_id,
        SystemSetting.key.in_(["github_pat_enc", "github_connection_json"]),
    ).delete(synchronize_session=False)
    db.query(VulnerabilityFinding).filter(
        VulnerabilityFinding.organization_id == organization_id,
        VulnerabilityFinding.id.like("GH-VULN-%"),
    ).delete(synchronize_session=False)
    db.query(SecurityEvent).filter(
        SecurityEvent.organization_id == organization_id,
        SecurityEvent.id.like("GH-EVT-%"),
    ).delete(synchronize_session=False)
    db.commit()
    return {"connected": False}
