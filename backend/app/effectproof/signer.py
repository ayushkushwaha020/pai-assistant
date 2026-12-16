from __future__ import annotations

import base64
from pathlib import Path

from cryptography.exceptions import InvalidSignature
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import (
    Ed25519PrivateKey,
    Ed25519PublicKey,
)

from app.core.config import get_settings
from app.core.dpapi import is_windows_dpapi_available, protect_bytes, unprotect_bytes
from app.core.security import sha256_hex


GENESIS_HASH = "0" * 64


class EffectProofKeyManager:
    """Manages the local Ed25519 signing identity isolated from AI agents."""

    def __init__(self, key_dir: Path | None = None) -> None:
        settings = get_settings()
        self.key_dir = key_dir or settings.effectproof_key_dir
        self.key_dir.mkdir(parents=True, exist_ok=True)
        self._priv_path = self.key_dir / "effectproof_ed25519.pem"
        self._pub_path = self.key_dir / "effectproof_ed25519.pub"

    def _load_or_create(self) -> Ed25519PrivateKey:
        if self._priv_path.exists():
            raw = self._priv_path.read_bytes()
            plain_raw, was_sealed = unprotect_bytes(raw)
            if not was_sealed and is_windows_dpapi_available():
                self._priv_path.write_bytes(protect_bytes(plain_raw))
            key = serialization.load_pem_private_key(plain_raw, password=None)
            if not isinstance(key, Ed25519PrivateKey):
                raise ValueError("Invalid EffectProof private key type.")
            return key
        private_key = Ed25519PrivateKey.generate()
        priv_bytes = private_key.private_bytes(
            encoding=serialization.Encoding.PEM,
            format=serialization.PrivateFormat.PKCS8,
            encryption_algorithm=serialization.NoEncryption(),
        )
        pub_bytes = private_key.public_key().public_bytes(
            encoding=serialization.Encoding.Raw,
            format=serialization.PublicFormat.Raw,
        )
        self._priv_path.write_bytes(protect_bytes(priv_bytes))
        self._pub_path.write_text(base64.b64encode(pub_bytes).decode("ascii"), encoding="utf-8")
        return private_key

    def sign_digest(self, digest_hex: str) -> tuple[str, str]:
        priv = self._load_or_create()
        signature = priv.sign(digest_hex.encode("ascii"))
        pub_raw = priv.public_key().public_bytes(
            encoding=serialization.Encoding.Raw,
            format=serialization.PublicFormat.Raw,
        )
        return (
            base64.b64encode(signature).decode("ascii"),
            base64.b64encode(pub_raw).decode("ascii"),
        )

    @staticmethod
    def verify_signature(digest_hex: str, signature_b64: str, public_key_b64: str) -> bool:
        try:
            pub_raw = base64.b64decode(public_key_b64.encode("ascii"))
            sig_raw = base64.b64decode(signature_b64.encode("ascii"))
            pub = Ed25519PublicKey.from_public_bytes(pub_raw)
            pub.verify(sig_raw, digest_hex.encode("ascii"))
            return True
        except (InvalidSignature, ValueError):
            return False


def compute_chain_hash(sequence_number: int, previous_hash: str, evidence_hash: str) -> str:
    return sha256_hex(f"{sequence_number}:{previous_hash}:{evidence_hash}")
