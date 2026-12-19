# One artifact, two environments

```text
ghcr.io/nikitakasianenko/catshop@sha256:8ba2fb2c9e84994353200dd2523902744c89e58d0b3a78c6b03492df7ba09a34
```

Built once, from commit `93f59ec`, by run
[50480733218](https://github.com/NikitaKasianenko/catshop-labs/actions/runs/50480733218).
Both deploy jobs received this digest from the `resolve` job; neither builds nor pulls a tag.

| environment | deployed by | answers at | `/ready` config |
|---|---|---|---|
| `integration` | [job](https://github.com/NikitaKasianenko/catshop-labs/actions/runs/50480733218/job/155762392733) | <https://grizik.tech/NikitaKasianenko/integration/ready> | `98dd16d0d99ec32e` |
| `prod` | [job](https://github.com/NikitaKasianenko/catshop-labs/actions/runs/50480733218/job/155762899064) | <https://grizik.tech/NikitaKasianenko/prod/ready> | `a8be77cc930a4dfe` |

The Environments page:
[integration](https://github.com/NikitaKasianenko/catshop-labs/deployments/integration) ·
[prod](https://github.com/NikitaKasianenko/catshop-labs/deployments/prod)

## The order it happened in (19 December, UTC)

| | |
|---|---|
| 11:16:43 – 11:17:25 | `build` pushes the image |
| 11:17:27 – 11:17:30 | `resolve` turns the tag into the digest |
| 11:17:32 – 11:18:00 | `edge` applies the front door, with nothing behind it |
| 11:18:03 – 11:19:13 | `integration` applies, its second plan is empty, `/version` reports the digest |
| 11:19:16 – 11:19:50 | `qa` runs six tests against the integration URL |
| 11:19:50 – 11:22:21 | `prod` waits for a human; `/prod/health` answers 502 |
| 11:22:21 – 11:23:32 | approved by NikitaKasianenko; `prod` applies the same digest |
