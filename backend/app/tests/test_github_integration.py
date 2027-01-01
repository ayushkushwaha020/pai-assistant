from __future__ import annotations

import json
import httpx
from fastapi.testclient import TestClient

import app.integrations.github_client as gh_mod


def _mock_github_transport(request: httpx.Request) -> httpx.Response:
    path = request.url.path
    if path == "/user":
        return httpx.Response(200, json={"login": "ayushkushwaha020"})
    if path in {"/user/repos", "/users/ayushkushwaha020/repos"}:
        return httpx.Response(
            200,
            json=[
                {
                    "full_name": "ayushkushwaha020/pai-assistant",
                    "name": "pai-assistant",
                    "private": False,
                    "default_branch": "main",
                    "language": "Python",
                    "stargazers_count": 10,
                    "open_issues_count": 2,
                    "html_url": "https://github.com/ayushkushwaha020/pai-assistant",
                }
            ],
        )
    if path.endswith("/commits"):
        return httpx.Response(
            200,
            json=[{"sha": "1234567abcdef", "commit": {"message": "feat: add github security audit"}}],
        )
    if path.endswith("/pulls"):
        return httpx.Response(200, json=[{"number": 3}])
    if path.endswith("/actions/runs"):
        return httpx.Response(200, json={"workflow_runs": [{"status": "completed", "conclusion": "failure"}]})
    if path.endswith("/contents/"):
        return httpx.Response(200, json=[{"name": "README.md"}, {"name": ".env"}])
    if "/branches/" in path:
        return httpx.Response(200, json={"protected": False})
    if path.endswith("/dependabot/alerts"):
        return httpx.Response(200, json=[{"number": 1}])
    if path.endswith("/secret-scanning/alerts"):
        return httpx.Response(200, json=[])
    return httpx.Response(404, json={"message": "Not Found"})


def test_github_connect_scan_masks_pat_and_disconnects(
    client: TestClient, desktop_headers: dict[str, str], monkeypatch
):
    real_async_client = httpx.AsyncClient

    def _patched_client(*args, **kwargs):
        kwargs["transport"] = httpx.MockTransport(_mock_github_transport)
        return real_async_client(*args, **kwargs)

    monkeypatch.setattr(gh_mod.httpx, "AsyncClient", _patched_client)

    # Unauthenticated access must fail
    unauth = client.get("/api/v1/integrations/github/status")
    assert unauth.status_code == 401

    secret_token = "ghp_super_secret_pat_token_987654"
    res = client.post(
        "/api/v1/integrations/github/connect",
        headers=desktop_headers,
        json={"github_username": "ayushkushwaha020", "personal_access_token": secret_token},
    )
    assert res.status_code == 200, res.text
    payload = res.json()
    assert payload["connected"] is True
    assert payload["connection"]["github_username"] == "ayushkushwaha020"
    assert payload["connection"]["has_token"] is True
    assert secret_token not in json.dumps(payload)
    assert payload["repos"][0]["exposed_sensitive_files"] == ".env"
    assert payload["repos"][0]["latest_ci_status"] == "FAILURE"
    assert payload["repos"][0]["security_score"] < 100

    # Security events & vulnerabilities must include the live GitHub findings
    sec = client.get("/api/v1/security/events", headers=desktop_headers)
    assert sec.status_code == 200
    sec_text = json.dumps(sec.json())
    assert "Sensitive file exposure in ayushkushwaha020/pai-assistant" in sec_text
    assert "GITHUB_CI_FAILURE" in sec_text

    # Rescan uses stored DPAPI PAT without re-submitting token
    resync = client.post("/api/v1/integrations/github/sync", headers=desktop_headers)
    assert resync.status_code == 200
    assert resync.json()["connection"]["repo_count"] == 1

    # Disconnect wipes credentials & GitHub findings cleanly
    disc = client.delete("/api/v1/integrations/github", headers=desktop_headers)
    assert disc.status_code == 200
    assert disc.json()["connected"] is False

    status_after = client.get("/api/v1/integrations/github/status", headers=desktop_headers)
    assert status_after.json()["connected"] is False
