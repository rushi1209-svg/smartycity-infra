# CI/CD pipeline

All Terraform runs through GitHub Actions. Nobody applies from a laptop except `bootstrap/`.

## Workflows

| Workflow | Trigger | What it does |
|---|---|---|
| `pr.yaml` | pull request to `main` | fmt, validate, tflint, trivy, checkov; then a plan per affected env, posted as a PR comment |
| `apply.yaml` | push to `main` | plan shown in the run summary; after approval in the GitHub Environment of the same name, plans again and applies only if the changes match, one env at a time |
| `drift.yaml` | nightly, manual | plan of every env; opens a `drift` issue when the plan is not empty and closes it when clean |

## Which environments run

`.github/scripts/detect-envs.sh` prints the matrix.

- `all` selects every `envs/<env>/` that has a `backend.hcl`.
- `diff <base>` selects envs whose files changed since `<base>`.
- A change to `.terraform-version`, `modules/` or `.github/actions|scripts/` selects every env.
- Envs without `backend.hcl` (account not created yet) are always skipped.

The script is covered by `.github/scripts/detect-envs.test.sh`, which runs in the PR workflow.

## Authentication

`.github/actions/tf-setup` reads `account_id`, `account_alias` and `region` from the env's
`terraform.tfvars`, then assumes `smartcity-<alias>-tf-plan` or `-tf-apply` through GitHub OIDC.
Those roles and the state bucket come from `bootstrap/`, which an admin runs once per account.
The action fails fast if any of the three values is missing.

## Conventions

- Provider lock files are committed and `terraform init` runs with `-lockfile=readonly`.
- Every job has a `timeout-minutes`.
- Actions are kept current by Dependabot (`.github/dependabot.yml`).
