from __future__ import annotations

import asyncio
import base64
import re
from pathlib import Path
from typing import Any

import httpx
from sqlalchemy.orm import Session

from app.core.config import PROJECT_ROOT
from app.local_ai.router import is_local_only_enforced


AYU_GAMES_PORTAL_URL = "https://rift-worlds.onrender.com/"
AYU_GAMES_REPO_URL = "https://github.com/ayushkushwaha020/AYU.GAMES"
LOCAL_RIFT_PATH = PROJECT_ROOT.parent / "rift"

LOCAL_FOLDER_MAP = {
    "timberfall": PROJECT_ROOT.parent / "timberfall",
    "tide-and-salvage": PROJECT_ROOT.parent / "tide-and-salvage",
    "crop-harvester-simulator": PROJECT_ROOT.parent / "every-last-grain",
    "hexabastion": PROJECT_ROOT.parent / "hexabastion",
    "deep-vein": PROJECT_ROOT.parent / "deep-vein",
}


def parse_games_ts(source_text: str) -> list[dict[str, Any]]:
    """Extracts verified game entries from RIFT / AYU.GAMES `src/data/games.ts`."""
    entries: list[dict[str, Any]] = []
    # Match each object literal in DEFAULT_GAMES cleanly
    blocks = re.findall(r"\{\s*id:\s*'([^']+)'(.*?)\n\s*\},", source_text, flags=re.DOTALL)
    for gid, body in blocks:
        def field(name: str, default: str = "") -> str:
            m = re.search(rf"{name}:\s*\n?\s*'([^']*)'", body)
            return m.group(1) if m else default

        hl_match = re.search(r"highlights:\s*\[([^\]]*)\]", body)
        highlights = (
            [h.strip().strip("'\"") for h in hl_match.group(1).split(",") if h.strip()]
            if hl_match
            else []
        )
        local_dir = LOCAL_FOLDER_MAP.get(gid)
        entries.append(
            {
                "id": gid,
                "title": field("title", gid),
                "category": field("categoryLabel", "GAME"),
                "biome": field("biomeTag", "WORLD"),
                "description": field("description"),
                "play_url": field("playUrl"),
                "repo_url": field("repoUrl"),
                "theme": field("theme", "cyber"),
                "status": field("status", "READY"),
                "highlights": highlights,
                "local_path": str(local_dir) if local_dir and local_dir.exists() else None,
                "live_state": "NOT_CHECKED",
            }
        )
    return entries


async def get_ayu_games_catalog(
    db: Session,
    *,
    organization_id: str,
    check_live: bool = False,
    http_client: httpx.AsyncClient | None = None,
) -> dict[str, Any]:
    local_only = is_local_only_enforced(db, organization_id)
    games_file = LOCAL_RIFT_PATH / "src" / "data" / "games.ts"
    source_used = "NONE"
    games: list[dict[str, Any]] = []

    if games_file.exists():
        games = parse_games_ts(games_file.read_text(encoding="utf-8", errors="ignore"))
        source_used = f"LOCAL_WORKSPACE ({games_file})"
    elif not local_only:
        owns = http_client is None
        client = http_client or httpx.AsyncClient(timeout=10.0)
        try:
            r = await client.get(
                "https://api.github.com/repos/ayushkushwaha020/AYU.GAMES/contents/src/data/games.ts",
                headers={"User-Agent": "PAI-GameZone/2.0"},
            )
            if r.status_code == 200 and isinstance(r.json(), dict) and r.json().get("content"):
                text = base64.b64decode(r.json()["content"]).decode("utf-8", "ignore")
                games = parse_games_ts(text)
                source_used = "GITHUB_REPO (ayushkushwaha020/AYU.GAMES)"
        finally:
            if owns:
                await client.aclose()

    portal_live_state = "NOT_CHECKED"
    if check_live and not local_only:
        owns = http_client is None
        client = http_client or httpx.AsyncClient(timeout=6.0, follow_redirects=True)
        try:
            async def ping(url: str) -> str:
                if not url:
                    return "UNAVAILABLE"
                try:
                    resp = await client.head(url)
                    return "ONLINE" if resp.status_code < 400 else f"HTTP_{resp.status_code}"
                except Exception:
                    return "COLD_OR_OFFLINE"

            urls = [AYU_GAMES_PORTAL_URL] + [g["play_url"] for g in games]
            statuses = await asyncio.gather(*(ping(u) for u in urls))
            portal_live_state = statuses[0]
            for g, st in zip(games, statuses[1:]):
                g["live_state"] = st
        finally:
            if owns:
                await client.aclose()

    return {
        "portal_name": "AYU.GAMES — RIFT Blocky Browser Worlds",
        "portal_url": AYU_GAMES_PORTAL_URL,
        "portal_repo_url": AYU_GAMES_REPO_URL,
        "local_portal_path": str(LOCAL_RIFT_PATH) if LOCAL_RIFT_PATH.exists() else None,
        "portal_live_state": portal_live_state,
        "source_used": source_used,
        "iframe_note": "AYU.GAMES enforces X-Frame-Options: DENY for security; launch worlds cleanly in dedicated tabs.",
        "local_only_mode": local_only,
        "games": games,
    }
