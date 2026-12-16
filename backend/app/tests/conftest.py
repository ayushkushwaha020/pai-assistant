from __future__ import annotations

import os
import shutil
from pathlib import Path

import pytest
from fastapi.testclient import TestClient

SCRATCH_TEST_DIR = Path(r"F:\anti gravity\.scratch\pytest_pai")
if SCRATCH_TEST_DIR.exists():
    shutil.rmtree(SCRATCH_TEST_DIR, ignore_errors=True)
SCRATCH_TEST_DIR.mkdir(parents=True, exist_ok=True)

os.environ["PAI_DATA_DIR"] = str(SCRATCH_TEST_DIR / "data")
os.environ["PAI_EFFECTPROOF_KEY_DIR"] = str(SCRATCH_TEST_DIR / "keys")
os.environ["PAI_DATABASE_URL"] = f"sqlite:///{(SCRATCH_TEST_DIR / 'test_pai.db').as_posix()}"
os.environ["PAI_LOCAL_ONLY_MODE"] = "true"
os.environ["OLLAMA_NO_CLOUD"] = "1"

from app.core.config import get_settings  # noqa: E402

get_settings.cache_clear()

from app.core.security import CredentialVault  # noqa: E402
from app.database.seed import seed_database  # noqa: E402
from app.database.session import Base, SessionLocal, engine  # noqa: E402
from app.main import app  # noqa: E402


@pytest.fixture(scope="session", autouse=True)
def setup_test_db():
    Base.metadata.drop_all(bind=engine)
    Base.metadata.create_all(bind=engine)
    with SessionLocal() as db:
        seed_database(db)
    yield


@pytest.fixture()
def client():
    with TestClient(app) as c:
        yield c


@pytest.fixture()
def desktop_headers(client: TestClient) -> dict[str, str]:
    launch_tok = CredentialVault().get_or_create_desktop_launch_token()
    resp = client.post(
        "/api/v1/auth/desktop-session",
        json={
            "user_id": "usr-owner-01",
            "organization_id": "org-nova-commerce",
            "launch_token": launch_tok,
        },
    )
    assert resp.status_code == 200, resp.text
    token = resp.json()["access_token"]
    return {"Authorization": f"Bearer {token}"}


@pytest.fixture()
def acme_headers(client: TestClient) -> dict[str, str]:
    launch_tok = CredentialVault().get_or_create_desktop_launch_token()
    resp = client.post(
        "/api/v1/auth/desktop-session",
        json={
            "user_id": "usr-acme-01",
            "organization_id": "org-acme-isolated",
            "launch_token": launch_tok,
        },
    )
    assert resp.status_code == 200, resp.text
    token = resp.json()["access_token"]
    return {"Authorization": f"Bearer {token}"}
