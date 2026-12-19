# catshop: from a commit to two running environments

A small shop for cats, and the pipeline that tests it, publishes it, deploys it twice and watches
it. Built lab by lab in the KSE course "CI/CD and Cloud Deployment"; the assignments come from
[catshop-labs](https://github.com/kse-ci-cd-basics-course/catshop-labs).

| | |
|---|---|
| integration | <https://grizik.tech/NikitaKasianenko/integration/ready> |
| prod | <https://grizik.tech/NikitaKasianenko/prod/ready> |
| metrics | <https://grizik.tech/obs/vmui/>, `{student="NikitaKasianenko"}` |

The server removes a space nobody has touched for 48 hours. If the links are dead, run the pipeline
again: *Actions → lab 5 → Run workflow*.

## What happens to a commit

```text
build ─> resolve ─> edge ─> integration ─> qa ─> (a human approves) ─> prod
```

[`lab-05.yml`](.github/workflows/lab-05.yml) builds one image and turns its tag into a digest.
Everything after that is handed the digest. Terraform applies the front door, then integration; a
test suite runs against integration's public URL; prod waits for an approval and gets the same
bytes. Each apply is followed by a second plan that must be empty. A pull request builds and plans,
and applies nothing.

**Roll back:** run the same workflow with `digest` set to an earlier `sha256:…`. Nothing is built.

## What runs

```text
Caddy ─> edge nginx ─┬─> /integration/ ─> proxy ─> app-0, app-1 ─> its own postgres
   (the one port)    └─> /prod/        ─> proxy ─> app-0, app-1 ─> its own postgres
```

Three Terraform roots, three states, so destroying one environment cannot take the other or the
front door with it: [`edge`](lab-05/edge), [`envs/integration`](lab-05/envs/integration),
[`envs/prod`](lab-05/envs/prod). Both environments call the same
[`modules/stack`](lab-05/modules/stack).

State is on the course server, locked. No credential is stored for the server or the state: each
job trades a GitHub OIDC token for a one-hour certificate.

## To run it in a fork

Two GitHub Environments, `integration` and `prod`, each with its own values of the secrets
`DB_PASSWORD` and `APP_SECRET` and the variable `CAT_GREETING`. Give `prod` a required reviewer and
restrict it to `main`. The server only admits people on the course roster.

## The folders

| | |
|---|---|
| [`lab-01`](lab-01) | an image and a Compose stack that keeps its data |
| [`lab-02`](lab-02) | unit tests, a build, an image on GHCR |
| [`lab-03`](lab-03) | reusable workflows, caches, QA against a digest |
| [`lab-04`](lab-04) | a first stack in Terraform; its space now belongs to lab 5 |
| [`lab-05`](lab-05) | **what runs today**: the application, the Terraform and the QA suite |
| [`lab-06`](lab-06) | what the metrics say, an alert, and a metrics platform for a laptop |

Labs 1 to 4 are kept as they were reviewed. Do not run *lab 4* while lab 5 is deployed: they want
the same port.
