from __future__ import annotations

import json
from fastapi.testclient import TestClient


def test_oauth_config_and_pkce_urls(client: TestClient, desktop_headers: dict[str, str]):
    res = client.post(
        "/api/v1/integrations/oauth/config",
        headers=desktop_headers,
        json={
            "github_client_id": "gh_cid_demo_123",
            "github_client_secret": "gh_secret_super_private",
            "google_client_id": "google_cid_demo_456",
            "google_client_secret": "google_secret_super_private",
        },
    )
    assert res.status_code == 200, res.text
    body = res.json()
    assert body["github_oauth_configured"] is True
    assert body["google_oauth_configured"] is True
    assert "super_private" not in json.dumps(body)

    gh_start = client.get("/api/v1/integrations/oauth/github/start", headers=desktop_headers)
    assert gh_start.status_code == 200
    assert "https://github.com/login/oauth/authorize" in gh_start.json()["auth_url"]
    assert "security_events" in gh_start.json()["auth_url"]

    g_start = client.get("/api/v1/integrations/oauth/google/start", headers=desktop_headers)
    assert g_start.status_code == 200
    g_url = g_start.json()["auth_url"]
    assert "https://accounts.google.com/o/oauth2/v2/auth" in g_url
    assert "code_challenge_method=S256" in g_url
    assert "gmail.readonly" in g_url
    assert "drive.readonly" in g_url
    assert "calendar.readonly" in g_url


def test_pr_copilot_portfolio_review_and_game_zone(
    client: TestClient, desktop_headers: dict[str, str]
):
    port = client.get("/api/v1/projects/portfolio", headers=desktop_headers)
    assert port.status_code == 200
    local_names = {p["name"] for p in port.json()["local_projects"]}
    assert "pai-assistant" in local_names
    assert "rift" in local_names

    rev = client.post(
        "/api/v1/projects/review",
        headers=desktop_headers,
        json={"target_id": "local:rift", "use_local_llm": False},
    )
    assert rev.status_code == 200, rev.text
    rv = rev.json()["reviews"][0]
    assert rv["name"] == "rift"
    assert 0 <= rv["total_score"] <= 100
    assert set(rv["factors"].keys()) == {
        "security",
        "architecture",
        "quality_ci",
        "documentation",
        "governance",
        "velocity",
    }

    gz = client.get("/api/v1/games/ayu-games?check_live=false", headers=desktop_headers)
    assert gz.status_code == 200, gz.text
    gz_body = gz.json()
    assert gz_body["portal_url"] == "https://rift-worlds.onrender.com/"
    titles = {g["title"] for g in gz_body["games"]}
    assert {"Timberfall", "Tide & Salvage", "Deep Vein"}.issubset(titles)
