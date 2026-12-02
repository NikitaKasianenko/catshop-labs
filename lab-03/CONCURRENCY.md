# Concurrency

```yaml
concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: ${{ github.ref != 'refs/heads/main' }}
```

The group is this workflow on this ref: `pipeline-lab-03-refs/heads/lab-03`. A push to `lab-03`
waits only for an earlier `lab-03` run of the same pipeline, never for `main` or for another
workflow.

**What was cancelled.** I pushed two commits 35 s apart:

- cancelled — https://github.com/NikitaKasianenko/catshop-labs/actions/runs/46934214991 (795031e,
  "a hung QA stack gives up after 15 minutes")
- the one that replaced it — https://github.com/NikitaKasianenko/catshop-labs/actions/runs/46934241659
  (6691e2c, "time limits on the unit and image jobs")

When the second push arrived the first run had finished `build / test` and `build / image`
(pushed `catshop:795031e…`) and its `qa / suite (…)` and `promote` jobs were cancelled before any step.

**Why that one was safe.** On a branch the newer commit contains everything the older one did, so
its result was going to be thrown away anyway. Nothing half-done was left: the image push had
completed, and the run never reached `promote`, so no `published.txt` came from an untested image.
The worst left-over is a tagged image nobody will pull.

**Where it would not be safe.** On `main` the same run publishes what gets deployed. Cancelling there
could kill a push halfway or skip `promote` for a commit that is already merged, so on `main`
`cancel-in-progress` is `false`: a second run queues behind the first instead of killing it.
