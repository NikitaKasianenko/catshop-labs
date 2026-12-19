"""The suite that stands between integration and prod. It tests a deployment, by URL."""
import os

import requests

BASE = os.environ["QA_BASE_URL"].rstrip("/")


def get(path):
    return requests.get(f"{BASE}{path}", timeout=10)


def test_it_runs_the_digest_that_was_resolved():
    assert get("/version").json()["digest"] == os.environ["QA_DIGEST"]


def test_it_is_the_environment_it_claims_to_be():
    body = get("/ready").json()
    assert body["ready"] is True
    assert body["env"] == os.environ["QA_ENV"]
    assert body["store"] == "postgres"


def test_it_was_given_its_own_secrets():
    body = get("/ready").json()
    assert body["secret"] != "unset"
    assert body["database"] != "unset"


def test_two_copies_answer():
    assert len({get("/whoami").json()["instance"] for _ in range(20)}) == 2


def test_visits_are_counted_in_one_database():
    counts = [get("/visits").json()["visits"] for _ in range(4)]
    assert counts == sorted(set(counts))


def test_the_prefix_is_stripped_and_unknown_paths_are_404():
    assert get("/health").text.strip() == "ok"
    assert get("/no-such-route").status_code == 404
