from __future__ import annotations

import json
from http.server import BaseHTTPRequestHandler, HTTPServer
import threading
from fastapi.testclient import TestClient


def test_cp02_remote_serverpod_blocked_by_default_in_local_only_mode(
    client: TestClient, desktop_headers: dict[str, str]
):
    cfg = client.patch(
        "/api/v1/sync/serverpod/config",
        headers=desktop_headers,
        json={"serverpod_url": "https://pai-relay.serverpod.space", "allow_cloud_relay": False},
    )
    assert cfg.status_code == 200
    assert cfg.json()["is_loopback"] is False

    push_blocked = client.post("/api/v1/sync/serverpod/push", headers=desktop_headers)
    assert push_blocked.status_code == 403
    assert "Local-Only Mode" in push_blocked.text

    # Reset back to loopback default
    client.patch(
        "/api/v1/sync/serverpod/config",
        headers=desktop_headers,
        json={"serverpod_url": "http://127.0.0.1:8080", "allow_cloud_relay": False},
    )


def test_cp02_serverpod_bundle_and_roundtrip_relay_with_effectproof(
    client: TestClient, desktop_headers: dict[str, str]
):
    # Create a pending approval first
    prop = client.post(
        "/api/v1/operations/propose",
        headers=desktop_headers,
        json={
            "action_type": "NOTIFY_DELAYED_ORDER",
            "target_resource": "ORD-9041",
            "reason": "Notify Horizon Retail via Serverpod mobile approval",
            "payload": {"order_id": "ORD-9041"},
            "expected_result": {"customer_notified": True},
            "idempotency_key": "cp02-serverpod-9041",
        },
    )
    assert prop.status_code == 200
    approval_id = prop.json()["approval_id"]

    # Inspect sanitized bundle (must never include vault keys or private personal notes)
    bundle = client.get("/api/v1/sync/serverpod/bundle-preview", headers=desktop_headers).json()
    assert bundle["snapshot"]["organizationId"] == "org-nova-commerce"
    assert any(a["externalId"] == approval_id for a in bundle["approvals"])
    raw_dump = json.dumps(bundle)
    assert "BEGIN PRIVATE KEY" not in raw_dump
    assert "Dentist appointment" not in raw_dump

    cfg = client.get("/api/v1/sync/serverpod/config", headers=desktop_headers).json()
    expected_secret = cfg["relay_secret"]

    received_push: dict[str, object] = {}

    class MockServerpodHandler(BaseHTTPRequestHandler):
        def log_message(self, format, *args):
            return

        def do_POST(self):
            length = int(self.headers.get("Content-Length", "0"))
            body = json.loads(self.rfile.read(length).decode("utf-8"))
            if body.get("relaySecret") != expected_secret:
                self.send_response(401)
                self.end_headers()
                return
            if self.path == "/governance/syncFromDesktop":
                received_push["bundle"] = json.loads(body["bundleJson"])
                self.send_response(200)
                self.send_header("Content-Type", "application/json")
                self.end_headers()
                self.wfile.write(json.dumps({"synced": True}).encode("utf-8"))
            elif self.path == "/governance/pullPendingMobileDecisions":
                self.send_response(200)
                self.send_header("Content-Type", "application/json")
                self.end_headers()
                self.wfile.write(
                    json.dumps([
                        {"externalId": approval_id, "decision": "APPROVE", "decidedBy": "mobile:ayush"}
                    ]).encode("utf-8")
                )
            else:
                self.send_response(404)
                self.end_headers()

    srv = HTTPServer(("127.0.0.1", 0), MockServerpodHandler)
    port = srv.server_address[1]
    thread = threading.Thread(target=srv.serve_forever, daemon=True)
    thread.start()
    try:
        client.patch(
            "/api/v1/sync/serverpod/config",
            headers=desktop_headers,
            json={"serverpod_url": f"http://127.0.0.1:{port}"},
        )
        push_res = client.post("/api/v1/sync/serverpod/push", headers=desktop_headers)
        assert push_res.status_code == 200
        assert push_res.json()["ok"] is True
        assert "bundle" in received_push

        pull_res = client.post("/api/v1/sync/serverpod/pull", headers=desktop_headers)
        assert pull_res.status_code == 200
        applied = pull_res.json()["applied"]
        assert len(applied) == 1
        assert applied[0]["approval_id"] == approval_id
        assert applied[0]["outcome"]["verification_status"] == "VERIFIED"
    finally:
        srv.shutdown()
        srv.server_close()
