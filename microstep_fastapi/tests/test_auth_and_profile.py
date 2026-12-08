from fastapi.testclient import TestClient
from tests.conftest import register_and_headers


def test_health_and_auth_profile_wallet_flow(client: TestClient) -> None:
    health = client.get("/api/v1/health")
    assert health.status_code == 200
    assert health.json()["status"] == "ok"

    headers = register_and_headers(client, "niko", "pass1234")

    # Login & token refresh
    login_resp = client.post("/api/v1/auth/login", json={"username": "niko", "password": "pass1234"})
    assert login_resp.status_code == 200
    refresh_token = login_resp.json()["refresh_token"]
    assert login_resp.json()["user"]["coins_balance"] == 100

    refresh_resp = client.post("/api/v1/auth/refresh", json={"refresh_token": refresh_token})
    assert refresh_resp.status_code == 200

    # Bind email & password reset flow
    bind = client.post("/api/v1/auth/bind-email", json={"email": "niko@example.com"}, headers=headers)
    assert bind.status_code == 200
    assert bind.json()["email"] == "niko@example.com"

    # Simulated currency purchase
    buy = client.post(
        "/api/v1/wallet/purchase-simulated",
        json={"pack_id": "medium_300"},
        headers=headers,
    )
    assert buy.status_code == 200
    assert buy.json()["coins_balance"] == 400
    assert buy.json()["added_coins"] == 300

    # Profile dashboard & settings
    settings_resp = client.patch(
        "/api/v1/profile/settings",
        json={"preferred_lang": "en", "reminder_time": "19:30"},
        headers=headers,
    )
    assert settings_resp.status_code == 200
    assert settings_resp.json()["preferred_lang"] == "en"

    dash = client.get("/api/v1/profile/me", headers=headers)
    assert dash.status_code == 200
    assert dash.json()["coins_balance"] == 400
