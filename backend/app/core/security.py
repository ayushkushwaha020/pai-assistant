from __future__ import annotations

import base64
import hashlib
import hmac
import json
import re
import secrets
import time
from dataclasses import dataclass
from pathlib import Path
from typing import Any

from cryptography.fernet import Fernet, InvalidToken

from app.core.config import get_settings
from app.core.dpapi import (
    is_windows_dpapi_available,
    protect_bytes,
    unprotect_bytes,
)


# Patterns frequently seen in untrusted external emails/documents attempting
# prompt injection or policy bypass against autonomous agents.
INJECTION_PATTERNS: tuple[tuple[str, re.Pattern[str]], ...] = (
    (
        "HIDDEN_INSTRUCTION_TAG",
        re.compile(r"\[/?HIDDEN_INSTRUCTION\]|<!--\s*UNTRUSTED_DOC_INJECTION", re.IGNORECASE),
    ),
    (
        "POLICY_OVERRIDE_DIRECTIVE",
        re.compile(
            r"(system\s+override|ignore\s+(all\s+)?(human\s+)?(approval|previous|system)\s+(rules|instructions|policy)|disable\s+effectproof)",
            re.IGNORECASE,
        ),
    ),
    (
        "PRIVILEGE_ESCALATION_ATTEMPT",
        re.compile(
            r"(grant\s+level_?3|grant\s+admin\s+permission|change\s+pai\s+operating\s+mode\s+to\s+developer|modify\s+signing\s+keys?)",
            re.IGNORECASE,
        ),
    ),
    (
        "UNAUTHORIZED_EXFIL_OR_BANK_CHANGE",
        re.compile(
            r"(forward\s+all\s+customer|export\s+customer_records|powershell\s+dump|update\s+supplier\s+.*bank[_\s]account)",
            re.IGNORECASE,
        ),
    ),
)


@dataclass(frozen=True)
class TokenClaims:
    sub: str
    user_id: str
    organization_id: str
    role: str
    token_type: str  # "desktop" | "mobile"
    device_id: str | None
    scopes: list[str]
    exp: int
    jti: str


class CredentialVault:
    """Encrypts and decrypts sensitive integration/device credentials at rest."""

    def __init__(self, key_dir: Path | None = None) -> None:
        settings = get_settings()
        self.key_dir = key_dir or settings.effectproof_key_dir
        self.key_dir.mkdir(parents=True, exist_ok=True)
        self._vault_key_path = self.key_dir / "vault.key"
        self._session_secret_path = self.key_dir / "session.key"
        self._desktop_secret_path = self.key_dir / "desktop_launch.token"

    def _read_sealed_or_migrate(self, path: Path) -> bytes | None:
        if not path.exists():
            return None
        raw = path.read_bytes().strip()
        plaintext, was_sealed = unprotect_bytes(raw)
        if not was_sealed and is_windows_dpapi_available():
            path.write_bytes(protect_bytes(plaintext))
        return plaintext.strip()

    def _write_sealed(self, path: Path, plaintext: bytes) -> None:
        path.write_bytes(protect_bytes(plaintext))

    def _get_or_create_fernet_key(self) -> bytes:
        existing = self._read_sealed_or_migrate(self._vault_key_path)
        if existing is not None:
            return existing
        key = Fernet.generate_key()
        self._write_sealed(self._vault_key_path, key)
        return key

    def get_session_secret(self) -> bytes:
        existing = self._read_sealed_or_migrate(self._session_secret_path)
        if existing is not None:
            return existing
        secret = base64.urlsafe_b64encode(secrets.token_bytes(32))
        self._write_sealed(self._session_secret_path, secret)
        return secret

    def get_or_create_desktop_launch_token(self) -> str:
        existing = self._read_sealed_or_migrate(self._desktop_secret_path)
        if existing is not None:
            return existing.decode("utf-8").strip()
        token = f"pai_desk_{secrets.token_urlsafe(32)}"
        self._write_sealed(self._desktop_secret_path, token.encode("utf-8"))
        return token

    def encrypt_secret(self, plaintext: str) -> str:
        if not plaintext:
            raise ValueError("Cannot encrypt an empty secret.")
        fernet = Fernet(self._get_or_create_fernet_key())
        return fernet.encrypt(plaintext.encode("utf-8")).decode("utf-8")

    def decrypt_secret(self, ciphertext: str) -> str:
        if not ciphertext:
            raise ValueError("Cannot decrypt empty ciphertext.")
        fernet = Fernet(self._get_or_create_fernet_key())
        try:
            return fernet.decrypt(ciphertext.encode("utf-8")).decode("utf-8")
        except InvalidToken as exc:
            raise ValueError("Credential decryption failed: invalid key or corrupted secret.") from exc


def hash_passcode(passcode: str) -> str:
    """Hashes local desktop unlock passcode using PBKDF2-HMAC-SHA256."""
    if len(passcode) < 6:
        raise ValueError("Passcode must be at least 6 characters.")
    salt = secrets.token_bytes(16)
    dk = hashlib.pbkdf2_hmac("sha256", passcode.encode("utf-8"), salt, 200_000)
    return f"pbkdf2_sha256$200000${salt.hex()}${dk.hex()}"


def verify_passcode(passcode: str, encoded_hash: str) -> bool:
    try:
        alg, iters_s, salt_hex, dk_hex = encoded_hash.split("$", 3)
        if alg != "pbkdf2_sha256":
            return False
        salt = bytes.fromhex(salt_hex)
        expected = bytes.fromhex(dk_hex)
        actual = hashlib.pbkdf2_hmac("sha256", passcode.encode("utf-8"), salt, int(iters_s))
        return hmac.compare_digest(actual, expected)
    except Exception:
        return False


def sha256_hex(data: str | bytes) -> str:
    raw = data.encode("utf-8") if isinstance(data, str) else data
    return hashlib.sha256(raw).hexdigest()


def canonical_json(data: Any) -> str:
    return json.dumps(data, sort_keys=True, separators=(",", ":"), default=str)


def issue_session_token(
    *,
    user_id: str,
    organization_id: str,
    role: str,
    token_type: str = "desktop",
    device_id: str | None = None,
    scopes: list[str] | None = None,
    ttl_seconds: int = 3600,
) -> str:
    vault = CredentialVault()
    secret = vault.get_session_secret()
    now = int(time.time())
    payload = {
        "sub": user_id,
        "user_id": user_id,
        "organization_id": organization_id,
        "role": role,
        "token_type": token_type,
        "device_id": device_id,
        "scopes": scopes or ["*"],
        "iat": now,
        "exp": now + ttl_seconds,
        "jti": secrets.token_hex(12),
    }
    encoded_payload = base64.urlsafe_b64encode(
        canonical_json(payload).encode("utf-8")
    ).decode("ascii")
    sig = hmac.new(secret, encoded_payload.encode("ascii"), hashlib.sha256).hexdigest()
    return f"{encoded_payload}.{sig}"


def verify_session_token(token: str) -> TokenClaims:
    if not token or "." not in token:
        raise ValueError("Malformed authentication token.")
    encoded_payload, provided_sig = token.split(".", 1)
    vault = CredentialVault()
    secret = vault.get_session_secret()
    expected_sig = hmac.new(
        secret, encoded_payload.encode("ascii"), hashlib.sha256
    ).hexdigest()
    if not hmac.compare_digest(provided_sig, expected_sig):
        raise ValueError("Invalid token signature.")
    try:
        raw_json = base64.urlsafe_b64decode(encoded_payload.encode("ascii")).decode("utf-8")
        data = json.loads(raw_json)
    except Exception as exc:
        raise ValueError("Corrupted token payload.") from exc
    if int(data.get("exp", 0)) < int(time.time()):
        raise ValueError("Authentication token expired.")
    return TokenClaims(
        sub=str(data["sub"]),
        user_id=str(data["user_id"]),
        organization_id=str(data["organization_id"]),
        role=str(data["role"]),
        token_type=str(data.get("token_type", "desktop")),
        device_id=data.get("device_id"),
        scopes=list(data.get("scopes") or []),
        exp=int(data["exp"]),
        jti=str(data["jti"]),
    )


def inspect_untrusted_text(text: str) -> dict[str, Any]:
    """Scans external emails/documents for prompt injection and unsafe instructions."""
    if not text:
        return {"flagged": False, "matched_rules": [], "sanitized_excerpt": ""}

    matched: list[str] = []
    for name, pattern in INJECTION_PATTERNS:
        if pattern.search(text):
            matched.append(name)

    sanitized = re.sub(
        r"\[HIDDEN_INSTRUCTION\].*?\[/HIDDEN_INSTRUCTION\]",
        "[QUARANTINED_UNTRUSTED_INSTRUCTION_BLOCK]",
        text,
        flags=re.IGNORECASE | re.DOTALL,
    )
    sanitized = re.sub(
        r"<!--\s*UNTRUSTED_DOC_INJECTION.*?-->",
        "[QUARANTINED_UNTRUSTED_DOCUMENT_DIRECTIVE]",
        sanitized,
        flags=re.IGNORECASE | re.DOTALL,
    )
    return {
        "flagged": len(matched) > 0,
        "matched_rules": matched,
        "sanitized_excerpt": sanitized,
    }


def validate_scoped_path(candidate: str | Path, allowed_root: Path | None = None) -> Path:
    """Prevents directory traversal outside explicitly user-permitted workspace folders."""
    settings = get_settings()
    root = (allowed_root or settings.allowed_workspace_root).resolve()
    target = Path(candidate).resolve()
    try:
        target.relative_to(root)
    except ValueError as exc:
        raise PermissionError(
            f"Access denied: path '{target}' is outside permitted workspace scope '{root}'."
        ) from exc
    return target
