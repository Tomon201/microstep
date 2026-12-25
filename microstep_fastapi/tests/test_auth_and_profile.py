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


def test_update_profile_username_email_and_conflicts(client: TestClient) -> None:
    headers_alice = register_and_headers(client, "alice", "pass1234")
    headers_bob = register_and_headers(client, "bob", "pass1234")

    # Set email for bob so we can verify 409 on duplicate email
    bob_email = client.patch(
        "/api/v1/profile/me",
        json={"email": "bob@example.com"},
        headers=headers_bob,
    )
    assert bob_email.status_code == 200
    assert bob_email.json()["email"] == "bob@example.com"

    # Update alice display_name, username, email, bio
    updated = client.patch(
        "/api/v1/profile/me",
        json={
            "display_name": "Alice Updated",
            "username": "Alice_New",
            "email": "ALICE@EXAMPLE.COM",
            "bio": "Learning fast",
        },
        headers=headers_alice,
    )
    assert updated.status_code == 200
    body = updated.json()
    assert body["display_name"] == "Alice Updated"
    assert body["username"] == "alice_new"
    assert body["email"] == "alice@example.com"
    assert body["bio"] == "Learning fast"

    # Reject duplicate username
    dup_user = client.patch(
        "/api/v1/profile/me",
        json={"username": "bob"},
        headers=headers_alice,
    )
    assert dup_user.status_code == 409

    # Reject duplicate email
    dup_email = client.patch(
        "/api/v1/profile/me",
        json={"email": "bob@example.com"},
        headers=headers_alice,
    )
    assert dup_email.status_code == 409

    # Clear email with empty string
    cleared = client.patch(
        "/api/v1/profile/me",
        json={"email": ""},
        headers=headers_alice,
    )
    assert cleared.status_code == 200
    assert cleared.json()["email"] is None


def test_change_password_flow(client: TestClient) -> None:
    headers = register_and_headers(client, "charlie", "oldpass123")

    # Wrong current password -> 400 (NOT 401 so client doesn't logout)
    wrong = client.post(
        "/api/v1/auth/change-password",
        json={"current_password": "wrongpassword", "new_password": "newpass123"},
        headers=headers,
    )
    assert wrong.status_code == 400

    # Same password -> 400
    same = client.post(
        "/api/v1/auth/change-password",
        json={"current_password": "oldpass123", "new_password": "oldpass123"},
        headers=headers,
    )
    assert same.status_code == 400

    # Valid change -> 200
    ok = client.post(
        "/api/v1/auth/change-password",
        json={"current_password": "oldpass123", "new_password": "newpass123"},
        headers=headers,
    )
    assert ok.status_code == 200

    # Old password fails, new password succeeds
    old_login = client.post(
        "/api/v1/auth/login",
        json={"username": "charlie", "password": "oldpass123"},
    )
    assert old_login.status_code == 401

    new_login = client.post(
        "/api/v1/auth/login",
        json={"username": "charlie", "password": "newpass123"},
    )
    assert new_login.status_code == 200

    # Guest account cannot change password -> 400
    guest_resp = client.post("/api/v1/auth/guest")
    assert guest_resp.status_code == 201
    guest_headers = {"Authorization": f"Bearer {guest_resp.json()['access_token']}"}
    guest_change = client.post(
        "/api/v1/auth/change-password",
        json={"current_password": "anything", "new_password": "newpass123"},
        headers=guest_headers,
    )
    assert guest_change.status_code == 400
