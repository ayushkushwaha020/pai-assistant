from __future__ import annotations

import base64
import io
import json
import secrets
from datetime import datetime, timedelta, timezone
from typing import Any

import qrcode
import qrcode.image.svg
from sqlalchemy.orm import Session

from app.core.config import get_settings
from app.core.security import issue_session_token, sha256_hex
from app.models import (
    DevicePermission,
    PairedDevice,
    PairingChallenge,
    SyncRecord,
)


DEFAULT_MOBILE_SCOPES = [
    "read:overview",
    "read:insights",
    "read:security",
    "read:market",
    "read:approvals",
    "write:approvals",
    "read:effectproof",
    "write:emergency_pause",
    "chat:instruct",
]


def create_pairing_challenge(db: Session, *, organization_id: str) -> dict[str, Any]:
    settings = get_settings()
    code = f"PAI-{secrets.token_hex(3).upper()}"
    nonce = secrets.token_hex(16)
    expires_at = datetime.now(timezone.utc) + timedelta(minutes=10)

    challenge = PairingChallenge(
        organization_id=organization_id,
        pairing_code=code,
        nonce=nonce,
        used=False,
        expires_at=expires_at,
    )
    db.add(challenge)
    db.commit()
    db.refresh(challenge)

    qr_payload = {
        "product": "PAI ASSISTANT",
        "organization_id": organization_id,
        "pairing_code": code,
        "nonce": nonce,
        "gateway_url": f"http://{settings.backend_host}:{settings.backend_port}/api/v1",
        "connection_modes": ["LOCAL_NETWORK", "SECURE_VPN"],
        "expires_at": expires_at.isoformat(),
    }

    img = qrcode.make(json.dumps(qr_payload), image_factory=qrcode.image.svg.SvgPathImage)
    buf = io.BytesIO()
    img.save(buf)
    svg_b64 = base64.b64encode(buf.getvalue()).decode("ascii")

    return {
        "challenge_id": challenge.id,
        "pairing_code": code,
        "nonce": nonce,
        "expires_at": expires_at.isoformat(),
        "qr_payload": qr_payload,
        "qr_svg_data_uri": f"data:image/svg+xml;base64,{svg_b64}",
    }


def complete_device_pairing(
    db: Session,
    *,
    pairing_code: str,
    nonce: str,
    device_name: str,
    platform: str = "android",
    connection_mode: str = "LOCAL_NETWORK",
    requested_scopes: list[str] | None = None,
) -> dict[str, Any]:
    challenge = (
        db.query(PairingChallenge)
        .filter(PairingChallenge.pairing_code == pairing_code)
        .first()
    )
    if not challenge:
        raise ValueError("Invalid pairing code.")
    if challenge.used:
        raise ValueError("Pairing code already consumed (replay rejected).")
    if challenge.nonce != nonce:
        raise ValueError("Invalid pairing nonce.")

    now = datetime.now(timezone.utc)
    exp = challenge.expires_at
    if exp.tzinfo is None:
        exp = exp.replace(tzinfo=timezone.utc)
    if now > exp:
        raise ValueError("Pairing challenge expired.")

    challenge.used = True
    device_secret = f"devsec_{secrets.token_urlsafe(32)}"
    device = PairedDevice(
        organization_id=challenge.organization_id,
        user_id="usr-owner-01",
        device_name=device_name,
        platform=platform,
        connection_mode=connection_mode,
        token_secret_hash=sha256_hex(device_secret),
        status="ACTIVE",
        last_sync_at=now,
    )
    db.add(device)
    db.flush()

    scopes = requested_scopes or DEFAULT_MOBILE_SCOPES
    # Explicitly strip any desktop-privileged scope if requested by mobile
    safe_scopes = [s for s in scopes if s in DEFAULT_MOBILE_SCOPES]
    for sc in safe_scopes:
        db.add(
            DevicePermission(
                device_id=device.id,
                organization_id=challenge.organization_id,
                scope=sc,
                allowed=True,
            )
        )

    db.add(
        SyncRecord(
            device_id=device.id,
            organization_id=challenge.organization_id,
            direction="PAIRING_HANDSHAKE",
            payload_summary=f"Paired {device_name} ({platform}) over {connection_mode}",
        )
    )
    db.commit()
    db.refresh(device)

    settings = get_settings()
    access_token = issue_session_token(
        user_id="usr-owner-01",
        organization_id=challenge.organization_id,
        role="MOBILE_COMPANION",
        token_type="mobile",
        device_id=device.id,
        scopes=safe_scopes,
        ttl_seconds=settings.sync_token_ttl_seconds,
    )

    return {
        "device_id": device.id,
        "organization_id": challenge.organization_id,
        "device_name": device.device_name,
        "platform": device.platform,
        "status": device.status,
        "granted_scopes": safe_scopes,
        "access_token": access_token,
        "token_ttl_seconds": settings.sync_token_ttl_seconds,
        "device_secret": device_secret,
    }


def refresh_mobile_token(
    db: Session,
    *,
    device_id: str,
    device_secret: str,
    replay_counter: int,
) -> dict[str, Any]:
    device = db.get(PairedDevice, device_id)
    if not device or device.status != "ACTIVE":
        raise PermissionError("Device not found or pairing revoked.")
    if sha256_hex(device_secret) != device.token_secret_hash:
        raise PermissionError("Invalid device credential.")
    if replay_counter <= device.last_replay_counter:
        raise PermissionError("Replay counter must strictly increment.")

    device.last_replay_counter = replay_counter
    device.last_sync_at = datetime.now(timezone.utc)
    scopes = [
        p.scope
        for p in db.query(DevicePermission)
        .filter(DevicePermission.device_id == device.id, DevicePermission.allowed.is_(True))
        .all()
    ]
    settings = get_settings()
    token = issue_session_token(
        user_id=device.user_id,
        organization_id=device.organization_id,
        role="MOBILE_COMPANION",
        token_type="mobile",
        device_id=device.id,
        scopes=scopes,
        ttl_seconds=settings.sync_token_ttl_seconds,
    )
    db.commit()
    return {
        "device_id": device.id,
        "access_token": token,
        "expires_in": settings.sync_token_ttl_seconds,
        "granted_scopes": scopes,
    }


def revoke_device(db: Session, *, device_id: str, organization_id: str) -> PairedDevice:
    device = (
        db.query(PairedDevice)
        .filter(PairedDevice.id == device_id, PairedDevice.organization_id == organization_id)
        .first()
    )
    if not device:
        raise KeyError("Device not found.")
    device.status = "REVOKED"
    db.add(
        SyncRecord(
            device_id=device.id,
            organization_id=organization_id,
            direction="REVOCATION",
            payload_summary=f"Revoked access for device {device.device_name}",
        )
    )
    db.commit()
    db.refresh(device)
    return device
