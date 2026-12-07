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
    """
    Verify that the API rejects requests to the protected /api/me endpoint
    when the X-User-Id header is missing.

    Expected result:
        HTTP 401 Unauthorized with a missing or invalid header error.
    """

    logger.info("Starting test: missing user ID authentication")

    status, body = _request_api("/api/me")

    logger.info("Validating response: expected HTTP 401, received {}", status)

    assert status == 401
    logger.info("Validating error message: {}", body.get("error"))
    assert body["error"] == "Missing or invalid X-User-Id header"
    logger.success("Test passed: requests without a user ID are rejected")


def test_non_numeric_user_id_returns_401():
    """
    Verify that the API rejects requests containing a non-numeric X-User-Id.

    Expected result:
        HTTP 401 Unauthorized with a missing or invalid header error.
    """
    logger.info("Starting test: non-numeric user ID authentication")

    status, body = _request_api("/api/me", user_id="not-a-number")

    logger.info("Validating response: expected HTTP 401, received {}", status)
    assert status == 401

    logger.info("Validating error message: {}", body.get("error"))
    assert body["error"] == "Missing or invalid X-User-Id header"

    logger.success("Test passed: non-numeric user IDs are rejected")


def test_unknown_user_id_returns_401():
    """
    Verify that the API rejects requests containing a syntactically valid
    user ID that does not exist in the system.

    Expected result:
        HTTP 401 Unauthorized with an 'Unknown user' error.
    """
    logger.info("Starting test: unknown user ID authentication")

    status, body = _request_api("/api/me", user_id=UNKNOWN_USER_ID)

    logger.info("Validating response: expected HTTP 401, received {}", status)
    assert status == 401

    logger.info("Validating error message: {}", body.get("error"))
    assert body["error"] == "Unknown user"

    logger.success("Test passed: unknown users are rejected")


def test_health_endpoint_requires_no_auth():
    """
    Verify that the health endpoint is publicly accessible and does not
    require an X-User-Id authentication header.

    Expected result:
        HTTP 200 OK with a JSON response indicating that the service is healthy.
    """
    logger.info("Starting test: public health endpoint")

    status, body = _request_api("/api/health")

    logger.info("Validating response: expected HTTP 200, received {}", status)
    assert status == 200

    logger.info("Validating health response body: {}", body)
    assert body == {"ok": True}

    logger.success("Test passed: health endpoint is accessible without authentication")


def test_me_returns_authenticated_user():
    """
    Verify that an authenticated administrator can access /api/me
    and receives their own user information.

    Expected result:
        HTTP 200 OK with the authenticated administrator's user details.
    """
    logger.info("Starting test: authenticated administrator profile")

    status, body = _request_api("/api/me", user_id=ADMIN_USER_ID)

    logger.info("Validating response: expected HTTP 200, received {}", status)
    assert status == 200

    expected_user = {
        "id": 1,
        "tenant_id": 1,
        "email": "admin@acme.test",
        "role": "admin",
    }

    logger.info("Validating authenticated user details")
    assert body == expected_user

    logger.success("Test passed: authenticated administrator receives correct profile")