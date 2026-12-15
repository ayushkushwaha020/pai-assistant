from __future__ import annotations

from fastapi import Depends, Header, HTTPException, status
from sqlalchemy.orm import Session

from app.core.security import TokenClaims, verify_session_token
from app.database.session import get_db
from app.models import OrganizationMember, PairedDevice


def get_current_claims(
    authorization: str | None = Header(default=None),
    db: Session = Depends(get_db),
) -> TokenClaims:
    """Enforces authenticated bearer session on every protected desktop or mobile endpoint."""
    if not authorization or not authorization.lower().startswith("bearer "):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Missing or invalid Bearer authentication token.",
        )
    token = authorization.split(" ", 1)[1].strip()
    try:
        claims = verify_session_token(token)
    except ValueError as exc:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail=str(exc),
        ) from exc

    # Verify tenant membership
    member = (
        db.query(OrganizationMember)
        .filter(
            OrganizationMember.organization_id == claims.organization_id,
            OrganizationMember.user_id == claims.user_id,
        )
        .first()
    )
    if not member:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail=f"User '{claims.user_id}' does not belong to organization '{claims.organization_id}'.",
        )

    # If mobile token, ensure paired device exists and is NOT revoked!
    if claims.token_type == "mobile":
        if not claims.device_id:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Mobile token missing device_id binding.",
            )
        device = db.get(PairedDevice, claims.device_id)
        if not device or device.organization_id != claims.organization_id:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Paired device not recognized.",
            )
        if device.status != "ACTIVE":
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Mobile device pairing has been revoked.",
            )

    return claims


def require_desktop_session(
    claims: TokenClaims = Depends(get_current_claims),
) -> TokenClaims:
    """Blocks mobile devices from claiming desktop-only administrative capabilities."""
    if claims.token_type != "desktop":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="This capability requires a local desktop session; mobile remote authority is restricted.",
        )
    return claims
