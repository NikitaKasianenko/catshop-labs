import os
import time

import requests

BASE = os.environ.get("QA_BASE_URL", "http://localhost:8080")
PARTNER = os.environ.get("QA_PROFILE", "") == "partner"


def test_ready_says_postgres():
    r = requests.get(f"{BASE}/ready", timeout=5)
    assert r.status_code == 200
    assert r.json() == {"ready": True, "store": "postgres"}


def test_visits_are_counted_in_postgres():
    body = requests.get(f"{BASE}/visits", timeout=5).json()
    assert body["store"] == "postgres"
    assert body["visits"] >= 1


def test_health_refuses_post():
    assert requests.post(f"{BASE}/health", timeout=5).status_code == 405


def test_price_echoes_the_sku_and_the_partner_it_asked():
    r = requests.get(f"{BASE}/price/ZX-9", timeout=10)
    assert r.json()["sku"] == "ZX-9"
    assert r.json()["source"].endswith("/v1/catalog/ZX-9")


def test_missing_partner_fails_fast_and_says_why():
    started = time.monotonic()
    r = requests.get(f"{BASE}/price/MK-II", timeout=10)
    elapsed = time.monotonic() - started
    if PARTNER:
        assert r.status_code == 200
        assert r.json()["currency"] == "UAH"
    else:
        assert r.status_code == 502
        assert r.json()["error"] in {"ConnectionError", "Timeout", "ReadTimeout", "ConnectTimeout"}
        assert elapsed < 3
