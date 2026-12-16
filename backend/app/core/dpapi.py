from __future__ import annotations

import base64
import ctypes
import os
from ctypes import wintypes


DPAPI_HEX_PREFIX = b"DPAPI:hex:"
DPAPI_B64_PREFIX = b"DPAPI:v1:"
CRYPTPROTECT_UI_FORBIDDEN = 0x1


class _DATA_BLOB(ctypes.Structure):
    _fields_ = [
        ("cbData", wintypes.DWORD),
        ("pbData", ctypes.POINTER(ctypes.c_ubyte)),
    ]


def is_windows_dpapi_available() -> bool:
    return os.name == "nt"


def key_protection_mode() -> str:
    return "WINDOWS_DPAPI" if is_windows_dpapi_available() else "FILE_SYSTEM_FALLBACK"


def protect_bytes(plaintext: bytes, entropy: bytes = b"PAI-ASSISTANT-V2") -> bytes:
    """Seals sensitive key material using Windows DPAPI (CryptProtectData) on Windows."""
    if not is_windows_dpapi_available():
        return plaintext

    crypt32 = ctypes.windll.crypt32
    kernel32 = ctypes.windll.kernel32

    in_buf = (ctypes.c_ubyte * len(plaintext)).from_buffer_copy(plaintext)
    in_blob = _DATA_BLOB(len(plaintext), in_buf)

    ent_buf = (ctypes.c_ubyte * len(entropy)).from_buffer_copy(entropy)
    ent_blob = _DATA_BLOB(len(entropy), ent_buf)

    out_blob = _DATA_BLOB()
    ok = crypt32.CryptProtectData(
        ctypes.byref(in_blob),
        "PAI ASSISTANT Key Material",
        ctypes.byref(ent_blob),
        None,
        None,
        CRYPTPROTECT_UI_FORBIDDEN,
        ctypes.byref(out_blob),
    )
    if not ok:
        raise OSError(f"Windows DPAPI CryptProtectData failed with WinError {ctypes.GetLastError()}")

    try:
        protected = ctypes.string_at(out_blob.pbData, out_blob.cbData)
    finally:
        kernel32.LocalFree(out_blob.pbData)

    return DPAPI_HEX_PREFIX + protected.hex().encode("ascii")


def unprotect_bytes(sealed: bytes, entropy: bytes = b"PAI-ASSISTANT-V2") -> tuple[bytes, bool]:
    """Unseals DPAPI-protected bytes; returns (plaintext_bytes, was_sealed)."""
    if sealed.startswith(DPAPI_HEX_PREFIX):
        raw_cipher = bytes.fromhex(sealed[len(DPAPI_HEX_PREFIX) :].decode("ascii").strip())
    elif sealed.startswith(DPAPI_B64_PREFIX):
        raw_cipher = base64.b64decode(sealed[len(DPAPI_B64_PREFIX) :])
    else:
        return sealed, False

    if not is_windows_dpapi_available():
        raise RuntimeError("Cannot unseal Windows DPAPI key material on non-Windows host.")

    crypt32 = ctypes.windll.crypt32
    kernel32 = ctypes.windll.kernel32

    in_buf = (ctypes.c_ubyte * len(raw_cipher)).from_buffer_copy(raw_cipher)
    in_blob = _DATA_BLOB(len(raw_cipher), in_buf)

    ent_buf = (ctypes.c_ubyte * len(entropy)).from_buffer_copy(entropy)
    ent_blob = _DATA_BLOB(len(entropy), ent_buf)

    out_blob = _DATA_BLOB()
    ok = crypt32.CryptUnprotectData(
        ctypes.byref(in_blob),
        None,
        ctypes.byref(ent_blob),
        None,
        None,
        CRYPTPROTECT_UI_FORBIDDEN,
        ctypes.byref(out_blob),
    )
    if not ok:
        raise OSError(f"Windows DPAPI CryptUnprotectData failed with WinError {ctypes.GetLastError()}")

    try:
        plaintext = ctypes.string_at(out_blob.pbData, out_blob.cbData)
    finally:
        kernel32.LocalFree(out_blob.pbData)

    return plaintext, True
