import json
import os
import time
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen
from utils import logger


BASE_URL = os.environ.get("BASE_URL", "http://127.0.0.1:3000").rstrip("/")
ADMIN_USER_ID = "1"
REGULAR_USER_ID = "2"
UNKNOWN_USER_ID = "999999"


def _request_api(path, method="GET", user_id=None, body=None):
    headers = {}

    if user_id is not None:
        headers["X-User-Id"] = user_id

    data = None
    if body is not None:
        data = json.dumps(body).encode("utf-8")
        headers["Content-Type"] = "application/json"

    request = Request(
        f"{BASE_URL}{path}",
        data=data,
        headers=headers,
        method=method,
    )

    start_time = time.perf_counter()

    logger.info("REQUEST: {} {}", method, path)

    try:
        with urlopen(request, timeout=5) as response:
            status = response.status
            payload = response.read()

    except HTTPError as error:
        status = error.code
        payload = error.read()

    except URLError:
        logger.exception("Connection failed: {} {}", method, path)
        raise

    elapsed = (time.perf_counter() - start_time) * 1000

    logger.info(
        "RESPONSE: {} {} | Status: {} | Duration: {:.2f} ms",
        method,
        path,
        status,
        elapsed,
    )

    return status, json.loads(payload) if payload else None


def test_missing_user_id_returns_401():
    status, body = _request_api("/api/me")

    assert status == 401
    assert body["error"] == "Missing or invalid X-User-Id header"


def test_non_numeric_user_id_returns_401():
    status, body = _request_api("/api/me", user_id="not-a-number")

    assert status == 401
    assert body["error"] == "Missing or invalid X-User-Id header"


def test_unknown_user_id_returns_401():
    status, body = _request_api("/api/me", user_id=UNKNOWN_USER_ID)

    assert status == 401
    assert body["error"] == "Unknown user"


def test_health_endpoint_requires_no_auth():
    status, body = _request_api("/api/health")

    assert status == 200
    assert body == {"ok": True}


def test_me_returns_authenticated_user():
    status, body = _request_api("/api/me", user_id=ADMIN_USER_ID)

    assert status == 200
    assert body == {
        "id": 1,
        "tenant_id": 1,
        "email": "admin@acme.test",
        "role": "admin",
    }


def test_non_admin_cannot_start_import():
    status, body = _request_api(
        "/api/imports",
        method="POST",
        user_id=REGULAR_USER_ID,
    )

    assert status == 403
    assert body["error"] == "Only admins can import users"


def test_protected_endpoints_access_matrix():
    endpoints = [
        ("GET", "/api/me"),
        ("GET", "/api/users"),
        ("PATCH", "/api/users/1"),
        ("POST", "/api/imports"),
        ("GET", "/api/imports"),
        ("GET", "/api/imports/1"),
    ]

    for method, path in endpoints:
        status, _ = _request_api(path, method=method)

        assert status == 401, f"{method} {path} should require authentication"