from __future__ import annotations

from pathlib import Path
from fastapi.testclient import TestClient

from app.core.config import get_settings
from app.core.dpapi import is_windows_dpapi_available, protect_bytes, unprotect_bytes
from app.core.security import CredentialVault, hash_passcode, verify_passcode
from app.effectproof.signer import EffectProofKeyManager


def test_cp01_unauthenticated_desktop_session_is_rejected(client: TestClient):
    # Calling desktop-session with neither launch_token nor passcode MUST return 401
    r_empty = client.post(
        "/api/v1/auth/desktop-session",
        json={"user_id": "usr-owner-01", "organization_id": "org-nova-commerce"},
    )
    assert r_empty.status_code == 401

    r_bad_tok = client.post(
        "/api/v1/auth/desktop-session",
        json={
            "user_id": "usr-owner-01",
            "organization_id": "org-nova-commerce",
            "launch_token": "pai_desk_forged_token",
        },
    )
    assert r_bad_tok.status_code == 401


def test_cp01_dpapi_seals_vault_and_effectproof_keys():
    secret = b"test-ed25519-sensitive-bytes-12345"
    sealed = protect_bytes(secret)
    if is_windows_dpapi_available():
        assert sealed.startswith(b"DPAPI:hex:")
        assert b"test-ed25519" not in sealed
    unsealed, was_sealed = unprotect_bytes(sealed)
    assert unsealed == secret
    if is_windows_dpapi_available():
        assert was_sealed is True

    # Verify EffectProof private key and vault keys on disk are actually sealed with DPAPI
    settings = get_settings()
    key_mgr = EffectProofKeyManager(settings.effectproof_key_dir)
    sig, pub = key_mgr.sign_digest("a" * 64)
    assert key_mgr.verify_signature("a" * 64, sig, pub)

    priv_disk = (Path(settings.effectproof_key_dir) / "effectproof_ed25519.pem").read_bytes()
    vault_disk = (Path(settings.effectproof_key_dir) / "vault.key").read_bytes()
    if is_windows_dpapi_available():
        assert priv_disk.startswith(b"DPAPI:hex:")
        assert vault_disk.startswith(b"DPAPI:hex:")
        assert b"BEGIN PRIVATE KEY" not in priv_disk


def test_cp01_passcode_setup_and_unlock_flow(client: TestClient):
    # PBKDF2 sanity
    h = hash_passcode("nova-secret-2026")
    assert verify_passcode("nova-secret-2026", h) is True
    assert verify_passcode("wrong-passcode", h) is False

    # Setup passcode without launch_token fails
    unauth_setup = client.post(
        "/api/v1/auth/setup-passcode",
        json={"new_passcode": "nova-pilot-99"},
    )
    assert unauth_setup.status_code == 401

    # Setup passcode WITH valid launch_token succeeds
    launch_tok = CredentialVault().get_or_create_desktop_launch_token()
    ok_setup = client.post(
        "/api/v1/auth/setup-passcode",
        json={"new_passcode": "nova-pilot-99", "launch_token": launch_tok},
    )
    assert ok_setup.status_code == 200
    assert ok_setup.json()["passcode_configured"] is True

    # Unlock with wrong passcode fails
    bad_unlock = client.post(
        "/api/v1/auth/desktop-session",
        json={"user_id": "usr-owner-01", "organization_id": "org-nova-commerce", "passcode": "nope123"},
    )
    assert bad_unlock.status_code == 401

    # Unlock with valid passcode succeeds and grants Bearer access
    good_unlock = client.post(
        "/api/v1/auth/desktop-session",
        json={"user_id": "usr-owner-01", "organization_id": "org-nova-commerce", "passcode": "nova-pilot-99"},
    )
    assert good_unlock.status_code == 200
    tok = good_unlock.json()["access_token"]
    me = client.get("/api/v1/auth/me", headers={"Authorization": f"Bearer {tok}"})
    assert me.status_code == 200
    assert me.json()["user_id"] == "usr-owner-01"

    # Health exposes DPAPI & strict auth status
    health = client.get("/api/v1/health").json()
    assert health["strict_desktop_auth"] is True
    if is_windows_dpapi_available():
        assert health["key_protection_mode"] == "WINDOWS_DPAPI"
