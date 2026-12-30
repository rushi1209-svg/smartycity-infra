# smartcity-infra

Terraform for the SmartCity platform. Terraform creates the cluster and its foundations;
**everything inside the cluster belongs to Argo CD**. The hand-off is `modules/argocd`
(Argo CD + one root Application).

```
bootstrap/        run once per AWS account by an admin: state bucket, KMS, GitHub OIDC roles
modules/          kms, vpc, eks, nodegroups, github-oidc-roles, argocd,
                  ecr, s3, secrets, route53, cloudfront-waf, backup, dr   (released as git tags)
envs/nonprod/     VPC + EKS (dev and staging namespaces) + Argo CD
envs/shared/      ECR (one repo per service), public DNS zone, artifacts bucket (no cluster)
envs/prod/        HA cluster (3 AZs) + Argo CD, secrets, S3, backups, CloudFront + WAF
envs/dr/          pilot-light cluster in ap-south-2 (same account as prod) + backup vault + replica bucket
.github/          PR plan, apply on main with approval, nightly drift
```

## Rules
- State: one encrypted, versioned S3 bucket per account, `use_lockfile = true` (no DynamoDB). Terraform 1.10.5.
- Modules are consumed as `git::...//modules/x?ref=<commit SHA>`, with the release tag in a comment. Change a module -> merge -> tag -> set `ref` to the tagged commit (`git rev-parse "vX.Y.Z^{commit}"`) in the env (separate PR). Module PRs therefore never plan an env.
- Providers pinned in `versions.tf`; **`.terraform.lock.hcl` is committed** for each env, bootstrap and module you run.
  Generate it for every platform you and CI use:
  `terraform providers lock -platform=linux_amd64 -platform=windows_amd64 -platform=darwin_arm64`
- CI authenticates only through GitHub OIDC (no AWS keys):
  `smartcity-<alias>-tf-plan` (read-only; PRs + nightly) and `smartcity-<alias>-tf-apply` (GitHub Environment + `refs/heads/main` only).

## First-time setup
1. Set your account ids / region placeholders (`000000000000`).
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

## Apply order across environments
1. `bootstrap` in each account (nonprod, shared, prod). DR uses the prod account's state bucket.
2. `shared` (ECR, DNS zone). Delegate the domain to its `zone_name_servers`.
3. `dr` BEFORE `prod`: it creates the backup vault and replica bucket that prod copies into.
4. `prod`. Create an NS record for the prod zone in the shared zone (`zone_name_servers` output).
5. `nonprod` is independent.

Second passes, once the pieces exist:
- `prod`: set `dr_replica_bucket_arn` and `dr_kms_key_arn` (outputs of `dr`) to switch on S3 replication.
- `prod`: set `cdn_origin_domain_name` to Kong's load balancer DNS name (created by Argo CD) to create CloudFront + WAF.
- `shared`: set `dr_region` to replicate ECR images to the DR region. Replicated repos need their own pull policy for the workload account; verify before relying on it for failover.
- Bootstrap `apply_environments` for the prod account must be `["prod", "dr"]`.
