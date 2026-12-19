# Three questions, and what the platform answered

Asked of `https://grizik.tech/obs/` at one fixed second, 2026-12-19 13:03:40 UTC, right after four
minutes of even traffic: 681 requests to `integration`, 680 to `prod`, the same five paths. Six of
integration's were `/cats?page=meow`, which the application answers with a 500.

Did anything arrive at all: `scrape_samples_scraped` was 74 and 62 for integration's copies, 61 and
61 for prod's.

## 1. What share of requests fails, by environment?

```promql
sum by (env) (rate(app_errors_total{student="NikitaKasianenko"}[5m]))
  / sum by (env) (rate(app_requests_total{student="NikitaKasianenko"}[5m]))
```

```text
{env="integration"}  0.0083
{env="prod"}         0
```

The six failures, and nothing else. A 404 does not count here: it is an answer, not a failure.

## 2. How slow is the slow end?

```promql
histogram_quantile(0.95,
  sum by (le, env) (rate(app_request_seconds_bucket{student="NikitaKasianenko"}[5m])))
```

```text
{env="integration"}  0.0843
{env="prod"}         0.0812
```

The 3 ms between them is not real. Both values fall into the bucket from 0.05 to 0.1 s, and
`histogram_quantile` draws a straight line through it: all it knows is "between 50 and 100 ms".
By route the tail is `/visits`, 0.32 s against 0.25 s, and that is the same artefact in a wider
bucket, 0.1 to 0.5 s, holding 15 requests in one environment and 10 in the other.

## 3. How much of `/cats` is answered within a millisecond?

```promql
sum by (env) (rate(app_request_seconds_bucket{student="NikitaKasianenko", route="/cats", le="0.001"}[5m]))
  / sum by (env) (rate(app_request_seconds_count{student="NikitaKasianenko", route="/cats"}[5m]))
```

```text
{env="integration"}  0.835
{env="prod"}         0.974
```

The same image, the same route, no database. What differs is configuration: integration runs with
`LOG_LEVEL=debug` and writes two lines per request where prod writes one. The six failed requests
are in integration's number too, at most 2 points of the 14. So debug logging is the likely cause,
not a proven one; the proof would be prod at `debug` for five minutes.
