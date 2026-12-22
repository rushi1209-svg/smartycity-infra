# smartcity-infra

Terraform for the SmartCity platform. Terraform creates the cluster and its foundations;
**everything inside the cluster belongs to Argo CD**. The hand-off is `modules/argocd`
(Argo CD + one root Application).

```
bootstrap/        run once per AWS account by an admin: state bucket, KMS, GitHub OIDC roles
modules/          kms, vpc, eks, nodegroups, github-oidc-roles, argocd   (versioned by git tag)
envs/nonprod/     VPC + EKS (dev and staging namespaces) + Argo CD        <- built so far
envs/{shared,prod,dr}/                                                    <- later, copy nonprod
.github/          PR plan, apply on main with approval, nightly drift
```

## Rules
- State: one encrypted, versioned S3 bucket per account, `use_lockfile = true` (no DynamoDB). Terraform 1.10.5.
- Modules are consumed as `git::...//modules/x?ref=vX.Y.Z`. Change a module -> merge -> tag -> bump `ref` in the env (separate PR). Module PRs therefore never plan an env.
- Providers pinned in `versions.tf`; **`.terraform.lock.hcl` is committed** for each env, bootstrap and module you run.
  Generate it for every platform you and CI use:
  `terraform providers lock -platform=linux_amd64 -platform=windows_amd64 -platform=darwin_arm64`
- CI authenticates only through GitHub OIDC (no AWS keys):
  `smartcity-<alias>-tf-plan` (read-only; PRs + nightly) and `smartcity-<alias>-tf-apply` (GitHub Environment + `refs/heads/main` only).

## First-time setup
1. Replace `YOUR_GITHUB_ORG` (module sources, `bootstrap/example.tfvars`, `terraform.tfvars`) and the account ids / region placeholders (`000000000000`).
2. Push the repo, then tag the modules: `git tag v0.1.0 && git push --tags`.
3. Per AWS account, with admin credentials: `cd bootstrap && terraform init && terraform apply -var-file=<alias>.tfvars`,
   then enable the `backend "s3"` block and `terraform init -migrate-state`.
4. Put the bootstrap `state_bucket` into `envs/<env>/backend.hcl`.
5. GitHub -> Settings -> Environments: create `nonprod`, `shared`, `prod`, `dr`. Add required reviewers
   (prod and shared = the "Orange" approvers) and restrict deployment branches to `main`.
6. Open a PR: static checks and `plan` per changed env run; merge to apply (after approval).

## Open points
- EKS API endpoint is public + CIDR-restricted so GitHub-hosted runners can reach it. Move to a private endpoint
  with self-hosted runners in the shared account when those exist.
- Apply role is `AdministratorAccess` until the resource set stabilises; narrow it, or add a permissions boundary.
- Argo CD does not yet have credentials for a private GitOps repo.
