# Drift — one web copy stopped behind Terraform's back

Run: <https://github.com/NikitaKasianenko/catshop-labs/actions/runs/48292334644>, job
`experiment · drift`. It is started by hand (`Run workflow`, `experiment = drift`) and runs after
`deploy`, with the same `DOCKER_HOST` certificate and the same state.

## What was done

`docker stop catshop-web-1` over the Docker API, without Terraform. The state still records that
container as running.

## What the users saw while it was down

```text
health 200 in 0.333561s
health 200 in 1.348083s
health 200 in 0.351700s
health 200 in 0.345561s
health 200 in 0.345401s
health 200 in 0.348899s
      6 web-0          <- six /whoami requests, all answered by the copy that was left
```

Every request got `200`. One took a second longer: nginx tried the stopped copy and waited out
`proxy_connect_timeout 1s`. `proxy_next_upstream error timeout …` then sent the same request to
`catshop-web-0`. After that, `max_fails=1 fail_timeout=10s` kept the dead copy out of the rotation,
so the next requests did not pay that second.

## What `plan` said

```text
  # docker_container.web[1] will be created
Plan: 1 to add, 0 to change, 0 to destroy.
plan exit code: 2
```

## What `apply` did

```text
docker_container.web[1]: Creating...
Apply complete! Resources: 1 added, 0 changed, 0 destroyed.
      4 web-0
      4 web-1          <- /whoami after the apply: two names again
```

## Why Terraform knew

Before planning, Terraform refreshes. It asks the provider to read every resource in the state by
its ID. The provider found `catshop-web-1` not running, so it dropped that container from the
refreshed state. The configuration still declares `web[1]`, so the plan has to create it. The
network, the volume, the database and `web[0]` read back as declared, which is why the plan names
one resource and not four.
