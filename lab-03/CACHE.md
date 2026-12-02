# Cache — cold against warm

Two stores:

- **pip** — `actions/cache@v4` on `~/.cache/pip`, one entry per job:
  `pip-Linux-unit-<hashFiles(requirements*.txt)>` and `pip-Linux-qa-<hashFiles(requirements-dev.txt)>`,
  with `restore-keys` falling back to the newest `pip-Linux-unit-` / `pip-Linux-qa-` entry.
- **docker layers** — buildx `cache-from: type=gha,scope=catshop-lab-03` and
  `cache-to: type=gha,mode=max,scope=catshop-lab-03`.

| run | what was cached | whole run |
|---|---|---|
| cold — https://github.com/NikitaKasianenko/catshop-labs/actions/runs/46933679376 | nothing: `Cache not found for input keys: pip-Linux-…`, pip downloads flask/psycopg in the image | **152 s** (2 min 32 s) |
| warm — https://github.com/NikitaKasianenko/catshop-labs/actions/runs/46934066673 | both: `Cache hit for: pip-Linux-unit-…`, `pip-Linux-qa-…`, every Dockerfile step `CACHED` | **116 s** (1 min 56 s) |

**Saved: 36 s per run, 24% faster.**

Per job (cold → warm):

| job | cold | warm |
|---|---|---|
| build / test (pip cache) | 13 s | 14 s |
| build / image (layer cache) | 63 s | 23 s |
| qa / suite (no-partner) | 42 s | 53 s |
| qa / suite (partner) | 58 s | 35 s |
| promote | 5 s | 11 s |

The layer cache did the work: the image job lost 40 s, because `pip install` inside the build
(and the 4.2 MB psycopg wheel download) became `CACHED`. The pip cache saved nothing measurable:
7 MB of wheels download from PyPI as fast as they restore from the cache. The QA rows move ±15 s
between runs with no cache involved — that is runner and Docker Hub noise, not the cache.
