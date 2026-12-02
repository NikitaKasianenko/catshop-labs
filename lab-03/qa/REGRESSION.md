# Regression cases

## The stack that was green without its database

**What happened (2 Dec, while building this stage).** I ran the published image on its own, with
no Postgres and no `DATABASE_URL`, and pointed the given suite at it. All five cases in
`test_smoke.py` passed. `/ready` answered `{"ready": true, "store": "file:/data/visits.txt"}`:
without `DATABASE_URL` the app quietly falls back to a counter file inside the container,
`/visits` still counts up, and `test_ready` only asks whether `ready` is true. A compose change that
dropped `DATABASE_URL` (a typo, a renamed variable) would ship an app that loses every visit on
restart, and the suite would stay green.

**The case it produced:** `test_ready_says_postgres` in `test_contract.py` asserts the whole answer,
`{"ready": True, "store": "postgres"}`, and `test_visits_are_counted_in_postgres` checks the
counter's store. Against that same database-less container both fail:

```
FAILED qa/test_contract.py::test_ready_says_postgres - AssertionError: assert {'ready': Tru...a/visits.txt'} == {'ready': Tru...': 'postgres'}
FAILED qa/test_contract.py::test_visits_are_counted_in_postgres - AssertionError: assert 'file' == 'postgres'
2 failed, 8 passed in 0.10s
```

**The check to require.** A branch rule on `main` would require the checks `qa / suite (no-partner)`
and `qa / suite (partner)` — the job names as GitHub shows them for the caller's `qa` job. Renaming
the `qa` job in `pipeline-lab-03.yml` or the `suite` job in `_qa.yml` renames the check, and the
rule would then wait for a check that never comes.
