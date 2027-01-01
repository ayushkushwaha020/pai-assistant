from __future__ import annotations

import base64
import hashlib
import json
import os
import secrets
import subprocess
from datetime import datetime, timedelta, timezone
from typing import Any
from urllib.parse import urlencode

import httpx
from sqlalchemy.orm import Session

from app.core.security import CredentialVault
from app.integrations.github_client import connect_and_sync_github
from app.models import Integration, IntegrationScope, SystemSetting


GOOGLE_SCOPES = [
    "openid",
    "email",
    "profile",
    "https://www.googleapis.com/auth/gmail.readonly",
    "https://www.googleapis.com/auth/gmail.compose",
    "https://www.googleapis.com/auth/drive.readonly",
    "https://www.googleapis.com/auth/documents.readonly",
    "https://www.googleapis.com/auth/spreadsheets.readonly",
    "https://www.googleapis.com/auth/calendar.readonly",
]

GITHUB_OAUTH_SCOPES = "repo read:user read:org security_events"
GITHUB_CALLBACK_URL = "http://127.0.0.1:8742/api/v1/integrations/oauth/github/callback"
GOOGLE_CALLBACK_URL = "http://127.0.0.1:8742/api/v1/integrations/oauth/google/callback"


def _get_setting(db: Session, org_id: str, key: str) -> str | None:
    row = (
        db.query(SystemSetting)
        .filter(SystemSetting.organization_id == org_id, SystemSetting.key == key)
        .first()
    )
    return row.value if row else None


def _upsert_setting(
    db: Session, org_id: str, key: str, value: str, updated_by: str = "owner"
) -> None:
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


def _resolve_oauth_creds(db: Session, org_id: str) -> dict[str, str]:
    vault = CredentialVault()

    def read_dec(key: str, env_name: str) -> str:
        raw = _get_setting(db, org_id, key)
        if raw:
            try:
                return vault.decrypt_secret(raw)
            except Exception:
                return ""
        return os.environ.get(env_name, "").strip()

    return {
        "github_client_id": read_dec("oauth_github_client_id_enc", "PAI_GITHUB_CLIENT_ID"),
        "github_client_secret": read_dec("oauth_github_client_secret_enc", "PAI_GITHUB_CLIENT_SECRET"),
        "google_client_id": read_dec("oauth_google_client_id_enc", "PAI_GOOGLE_CLIENT_ID"),
        "google_client_secret": read_dec("oauth_google_client_secret_enc", "PAI_GOOGLE_CLIENT_SECRET"),
    }


def _check_gh_cli_available() -> dict[str, Any]:
    try:
        proc = subprocess.run(
            ["gh", "auth", "status"],
            capture_output=True,
            text=True,
            timeout=4,
            check=False,
        )
        out = (proc.stdout or "") + "\n" + (proc.stderr or "")
        logged_in = proc.returncode == 0
        account = None
        for line in out.splitlines():
            if "Logged in to github.com account" in line:
                parts = line.strip().split("account")
                if len(parts) > 1:
                    account = parts[1].strip().split()[0]
                    break
        return {"available": True, "logged_in": logged_in, "account": account}
    except Exception:
        return {"available": False, "logged_in": False, "account": None}


def get_oauth_status(db: Session, org_id: str) -> dict[str, Any]:
    creds = _resolve_oauth_creds(db, org_id)
    vault = CredentialVault()

    google_raw = _get_setting(db, org_id, "google_oauth_tokens_enc")
    google_info: dict[str, Any] = {"connected": False, "email": None, "scopes": []}
    if google_raw:
        try:
            tok = json.loads(vault.decrypt_secret(google_raw))
            google_info = {
                "connected": True,
                "email": tok.get("email"),
                "scopes": tok.get("scopes", []),
                "updated_at": tok.get("updated_at"),
            }
        except Exception:
            pass

    return {
        "github_oauth_configured": bool(creds["github_client_id"] and creds["github_client_secret"]),
        "github_callback_url": GITHUB_CALLBACK_URL,
        "google_oauth_configured": bool(creds["google_client_id"] and creds["google_client_secret"]),
        "google_callback_url": GOOGLE_CALLBACK_URL,
        "gh_cli": _check_gh_cli_available(),
        "google": google_info,
    }


def save_oauth_app_config(
    db: Session,
    *,
    org_id: str,
    github_client_id: str | None = None,
    github_client_secret: str | None = None,
    google_client_id: str | None = None,
    google_client_secret: str | None = None,
    updated_by: str = "owner",
) -> dict[str, Any]:
    vault = CredentialVault()
    mapping = {
        "oauth_github_client_id_enc": github_client_id,
        "oauth_github_client_secret_enc": github_client_secret,
        "oauth_google_client_id_enc": google_client_id,
        "oauth_google_client_secret_enc": google_client_secret,
    }
    for key, val in mapping.items():
        if val is not None and val.strip():
            _upsert_setting(db, org_id, key, vault.encrypt_secret(val.strip()), updated_by)
    db.commit()
    return get_oauth_status(db, org_id)


def start_github_oauth(db: Session, org_id: str) -> dict[str, Any]:
    creds = _resolve_oauth_creds(db, org_id)
    if not creds["github_client_id"] or not creds["github_client_secret"]:
        raise ValueError(
            "GitHub OAuth Client ID/Secret not configured yet. Set them in Integrations -> OAuth App Setup, or click 'Login with Local GitHub CLI (gh)'."
        )
    state = secrets.token_urlsafe(24)
    _upsert_setting(
        db,
        org_id,
        "oauth_pending_github",
        json.dumps({"state": state, "created_at": datetime.now(timezone.utc).isoformat()}),
    )
    db.commit()
    qs = urlencode(
        {
            "client_id": creds["github_client_id"],
            "redirect_uri": GITHUB_CALLBACK_URL,
            "scope": GITHUB_OAUTH_SCOPES,
            "state": state,
        }
    )
    return {"auth_url": f"https://github.com/login/oauth/authorize?{qs}", "state": state}


async def complete_github_oauth(
    db: Session, *, code: str, state: str, http_client: httpx.AsyncClient | None = None
) -> dict[str, Any]:
    # Locate matching organization with this CSRF state
    pending_rows = db.query(SystemSetting).filter(SystemSetting.key == "oauth_pending_github").all()
    matched_org: str | None = None
    for row in pending_rows:
        try:
            data = json.loads(row.value)
            if secrets.compare_digest(str(data.get("state", "")), state):
                matched_org = row.organization_id
                db.delete(row)
                break
        except Exception:
            continue
    if not matched_org:
        raise PermissionError("Invalid or expired GitHub OAuth state parameter.")

    creds = _resolve_oauth_creds(db, matched_org)
    owns = http_client is None
    client = http_client or httpx.AsyncClient(timeout=12.0)
    try:
        resp = await client.post(
            "https://github.com/login/oauth/access_token",
            headers={"Accept": "application/json"},
            data={
                "client_id": creds["github_client_id"],
                "client_secret": creds["github_client_secret"],
                "code": code,
                "redirect_uri": GITHUB_CALLBACK_URL,
            },
        )
        resp.raise_for_status()
        tok = resp.json()
        access_token = tok.get("access_token")
        if not access_token:
            raise PermissionError(tok.get("error_description") or "GitHub OAuth token exchange failed.")
    finally:
        if owns:
            await client.aclose()

    return await connect_and_sync_github(
        db,
        organization_id=matched_org,
        github_username="",
        personal_access_token=access_token,
        updated_by="github_oauth",
    )


async def connect_github_via_gh_cli(db: Session, org_id: str) -> dict[str, Any]:
    """Explicit owner action: reads active token from local `gh auth token` and syncs GitHub."""
    proc = subprocess.run(
        ["gh", "auth", "token"],
        capture_output=True,
        text=True,
        timeout=5,
        check=False,
    )
    if proc.returncode != 0 or not proc.stdout.strip():
        raise PermissionError("Local `gh` CLI is not signed in. Run `gh auth login` or use GitHub OAuth / PAT.")
    token = proc.stdout.strip()
    return await connect_and_sync_github(
        db,
        organization_id=org_id,
        github_username="",
        personal_access_token=token,
        updated_by="gh_cli_session",
    )


def start_google_oauth(db: Session, org_id: str) -> dict[str, Any]:
    creds = _resolve_oauth_creds(db, org_id)
    if not creds["google_client_id"] or not creds["google_client_secret"]:
        raise ValueError(
            "Google OAuth Client ID/Secret not configured yet. Create a Web/Desktop OAuth client in Google Cloud Console and save it under Integrations -> OAuth App Setup."
        )
    state = secrets.token_urlsafe(24)
    verifier = secrets.token_urlsafe(48)
    challenge = base64.urlsafe_b64encode(hashlib.sha256(verifier.encode("ascii")).digest()).decode("ascii").rstrip("=")
    _upsert_setting(
        db,
        org_id,
        "oauth_pending_google",
        json.dumps(
            {
                "state": state,
                "verifier": verifier,
                "created_at": datetime.now(timezone.utc).isoformat(),
            }
        ),
    )
    db.commit()
    qs = urlencode(
        {
            "client_id": creds["google_client_id"],
            "redirect_uri": GOOGLE_CALLBACK_URL,
            "response_type": "code",
            "scope": " ".join(GOOGLE_SCOPES),
            "access_type": "offline",
            "prompt": "consent",
            "code_challenge": challenge,
            "code_challenge_method": "S256",
            "state": state,
        }
    )
    return {"auth_url": f"https://accounts.google.com/o/oauth2/v2/auth?{qs}", "state": state}


async def complete_google_oauth(
    db: Session, *, code: str, state: str, http_client: httpx.AsyncClient | None = None
) -> dict[str, Any]:
    pending_rows = db.query(SystemSetting).filter(SystemSetting.key == "oauth_pending_google").all()
    matched_org: str | None = None
    verifier: str = ""
    for row in pending_rows:
        try:
            data = json.loads(row.value)
            if secrets.compare_digest(str(data.get("state", "")), state):
                matched_org = row.organization_id
                verifier = str(data.get("verifier", ""))
                db.delete(row)
                break
        except Exception:
            continue
    if not matched_org:
        raise PermissionError("Invalid or expired Google OAuth state parameter.")

    creds = _resolve_oauth_creds(db, matched_org)
    vault = CredentialVault()
    owns = http_client is None
    client = http_client or httpx.AsyncClient(timeout=12.0)
    try:
        resp = await client.post(
            "https://oauth2.googleapis.com/token",
            data={
                "client_id": creds["google_client_id"],
                "client_secret": creds["google_client_secret"],
                "code": code,
                "code_verifier": verifier,
                "redirect_uri": GOOGLE_CALLBACK_URL,
                "grant_type": "authorization_code",
            },
        )
        resp.raise_for_status()
        tok = resp.json()
        access_token = tok.get("access_token")
        if not access_token:
            raise PermissionError("Google OAuth token exchange did not return access_token.")

        user_resp = await client.get(
            "https://www.googleapis.com/oauth2/v3/userinfo",
            headers={"Authorization": f"Bearer {access_token}"},
        )
        email = user_resp.json().get("email") if user_resp.status_code == 200 else None
    finally:
        if owns:
            await client.aclose()

    expires_at = (datetime.now(timezone.utc) + timedelta(seconds=int(tok.get("expires_in", 3600)))).isoformat()
    payload = {
        "email": email,
        "access_token": access_token,
        "refresh_token": tok.get("refresh_token"),
        "expires_at": expires_at,
        "scopes": (tok.get("scope") or "").split(),
        "updated_at": datetime.now(timezone.utc).isoformat(),
    }
    _upsert_setting(
        db,
        matched_org,
        "google_oauth_tokens_enc",
        vault.encrypt_secret(json.dumps(payload)),
        updated_by="google_oauth",
    )

    for prov in ["google_gmail", "google_drive", "google_calendar"]:
        intg = (
            db.query(Integration)
            .filter(Integration.organization_id == matched_org, Integration.provider == prov)
            .first()
        )
        if intg:
            intg.mode = "LIVE_OAUTH"
            intg.status = f"CONNECTED ({email or 'Google'})"
            intg.encrypted_credential = "dpapi-oauth-token"
            intg.last_sync_at = datetime.now(timezone.utc)

    db.commit()
    return {"connected": True, "email": email, "scopes": payload["scopes"]}


async def fetch_google_workspace_live(
    db: Session, org_id: str, http_client: httpx.AsyncClient | None = None
) -> dict[str, Any]:
    raw = _get_setting(db, org_id, "google_oauth_tokens_enc")
    if not raw:
        raise PermissionError("Google account is not connected yet.")
    vault = CredentialVault()
    tok = json.loads(vault.decrypt_secret(raw))
    access_token = tok.get("access_token")
    if not access_token:
        raise PermissionError("Stored Google OAuth token is empty.")

    owns = http_client is None
    client = http_client or httpx.AsyncClient(timeout=12.0)
    try:
        headers = {"Authorization": f"Bearer {access_token}"}
        gmail_r = await client.get(
            "https://gmail.googleapis.com/gmail/v1/users/me/messages?maxResults=5",
            headers=headers,
        )
        drive_r = await client.get(
            "https://www.googleapis.com/drive/v3/files?pageSize=8&fields=files(id,name,mimeType,modifiedTime)",
            headers=headers,
        )
        cal_r = await client.get(
            "https://www.googleapis.com/calendar/v3/calendars/primary/events?maxResults=5&singleEvents=true",
            headers=headers,
        )
        return {
            "connected": True,
            "email": tok.get("email"),
            "gmail_messages_count": len(gmail_r.json().get("messages", [])) if gmail_r.status_code == 200 else 0,
            "drive_files": drive_r.json().get("files", []) if drive_r.status_code == 200 else [],
            "calendar_events": [
                {"summary": e.get("summary"), "start": (e.get("start") or {}).get("dateTime") or (e.get("start") or {}).get("date")}
                for e in (cal_r.json().get("items", []) if cal_r.status_code == 200 else [])
            ],
        }
    finally:
        if owns:
            await client.aclose()


def disconnect_google_oauth(db: Session, org_id: str) -> dict[str, Any]:
    db.query(SystemSetting).filter(
        SystemSetting.organization_id == org_id,
        SystemSetting.key == "google_oauth_tokens_enc",
    ).delete(synchronize_session=False)
    for prov in ["google_gmail", "google_drive", "google_calendar"]:
        intg = (
            db.query(Integration)
            .filter(Integration.organization_id == org_id, Integration.provider == prov)
            .first()
        )
        if intg:
            intg.mode = "SYNTHETIC_TEST"
            intg.status = "CONNECTED_TEST"
            intg.encrypted_credential = None
    db.commit()
    return {"connected": False}
