# smartcity-infra: end-to-end proof of concept

**Audience:** engineers and approvers who will stand the platform up for the first time and need to
understand what each piece does, in what order, and how to tell it worked.

**Status when this was written (2026-12-29):** the code is complete and passes fmt, validate, tflint
and Trivy in CI. **Nothing has been deployed yet**: no AWS accounts exist, and every `account_id` is
the placeholder `000000000000`. CI therefore skips every environment (see section 7). This document is
the plan to take it from code to a running platform, and to prove each claim made about it.

---

## 1. What this PoC proves

| # | Claim | How it is proven |
|---|---|---|
| 1 | Infrastructure is fully code: VPC, EKS, node groups, KMS, ECR, DNS, backups, DR | `terraform apply` from an empty account, then `terraform plan` shows no changes |
| 2 | Nobody needs AWS keys: CI uses short-lived GitHub OIDC credentials | The workflow assumes a role with no stored secret; the same call fails from a fork or a non-`main` ref |
| 3 | A change goes PR, plan, review, approval, apply, with a full audit trail | A one-line change walked through the whole path (section 6, phase 6) |
| 4 | Terraform stops at the cluster; Argo CD owns everything inside it | After apply, Argo CD is running and syncing a root Application from the GitOps repo |
| 5 | Drift is detected, not discovered during an outage | Change something by hand; the nightly run opens an issue |
| 6 | DR is a pilot-light copy that can be raised on demand | `dr` environment exists in a second region with replicated data |

**Recommended minimal PoC:** do claims 1 to 5 with **one account and the `nonprod` environment only**
(bootstrap + nonprod). It is the cheapest and fastest path. `shared`, `prod` and `dr` are the same
patterns repeated and are covered in phase 9.

---

## 2. Architecture

```
                         GitHub (rushi1209-svg/smartycity-infra)
        ┌──────────────────────────────────────────────────────────────────┐
        │  PR  ─► static checks ─► plan per changed env ─► comment on PR   │
        │  merge to main ─► environment approval ─► fresh plan ─► apply    │
        │  nightly ─► plan -detailed-exitcode ─► drift issue               │
        └───────────────┬──────────────────────────────────────────────────┘
                        │ OIDC token (no AWS keys)
                        ▼
   ┌─────────────────────────────── AWS account (one per: nonprod, shared, prod) ───────────────┐
   │  IAM role  smartcity-<alias>-tf-plan   (read-only: PRs and nightly)                         │
   │  IAM role  smartcity-<alias>-tf-apply  (GitHub Environment + refs/heads/main only)          │
   │                                                                                             │
   │  S3 state bucket (versioned, KMS, TLS-only, S3-native locking)   ◄── created by bootstrap   │
   │                                                                                             │
   │  VPC ── private + public subnets ── NAT ── flow logs (KMS-encrypted)                        │
   │   └── EKS cluster (API auth mode, secrets envelope-encrypted)                               │
   │         └── managed node group                                                              │
   │               └── Argo CD + root Application  ◄── the hand-off                              │
   └──────────────────────────────────────────────┬──────────────────────────────────────────────┘
                                                  │ syncs
                                                  ▼
                              GitOps repo (rushi1209-svg/Microservices, path "argocd")
                              namespaces, Kafka, Apicurio, Mosquitto, ingestion service, ...
```

**The one rule that organises the repo:** Terraform builds the cluster and its foundations. Everything
*inside* the cluster (namespaces, workloads, config) belongs to Argo CD. The only line between them is
`modules/argocd`, which installs Argo CD and one root "app of apps".

### Environments

| Env | Account | Purpose | Notable settings |
|---|---|---|---|
| `bootstrap` | each | Run once per account by an admin: state bucket, state KMS key, CI roles | Local state first, then migrated into its own bucket |
| `shared` | shared | What every env consumes: ECR (one repo per service), public DNS zone, artifacts bucket | No cluster. ECR uses AES256 on purpose so other accounts can pull |
| `nonprod` | nonprod | One cluster hosting the dev and staging namespaces | 2 AZs, one NAT, 3x `m6i.large` |
| `prod` | prod | HA cluster, secrets, S3, backups, CloudFront + WAF | 3 AZs, NAT per AZ, 3x `m6i.xlarge` |
| `dr` | prod (region `ap-south-2`) | Pilot-light copy of prod | 1 small node (scale on failover), backup vault, replica bucket |

---

## 3. Repository tour

```
bootstrap/        run once per account: state bucket, KMS, GitHub OIDC roles
modules/          reusable building blocks (below)
envs/<env>/       one root config per environment: main.tf, variables.tf, terraform.tfvars,
                  backend.hcl, providers.tf, versions.tf, outputs.tf, .terraform.lock.hcl
.github/
  workflows/      pr.yaml (checks + plan), apply.yaml (approve + apply), drift.yaml (nightly)
  actions/tf-setup/  shared step: read tfvars, assume role via OIDC, terraform init
  scripts/        detect-envs.sh (which envs to run) and its test
docs/ci-workflows/   reference pipeline for the microservice repos (build, scan, push, sign, deploy)
.checkov.yaml  .trivyignore  .tflint.hcl  .pre-commit-config.yaml  .terraform-version (1.10.5)
```

### Modules

| Module | Creates | Used by |
|---|---|---|
| `kms` | A customer-managed key with rotation and an alias; optionally lets CloudWatch Logs use it | all |
| `vpc` | VPC, public and private subnets per AZ, internet gateway, NAT (shared or per AZ), route tables, locked-down default security group, KMS-encrypted flow logs | nonprod, prod, dr |
| `eks` | Cluster, IAM role, KMS-encrypted secrets and logs, add-ons, access entries for admins and a read-only viewer (the plan role) | nonprod, prod, dr |
| `nodegroups` | Managed node groups from a map, node IAM role, EBS encryption | nonprod, prod, dr |
| `argocd` | Helm release of Argo CD plus the root Application pointing at the GitOps repo | nonprod, prod, dr |
| `github-oidc-roles` | The GitHub OIDC provider and the `plan` and `apply` roles with their trust policies | bootstrap |
| `ecr` | One repository per service, immutable tags, lifecycle rules, cross-account pull, optional cross-region replication | shared |
| `s3` | Encrypted, versioned bucket with lifecycle, optional cross-region replication | shared, prod |
| `secrets` | Secrets Manager secrets (values are set outside Terraform), replicas in the DR region, External Secrets Operator role and Pod Identity association | prod, dr |
| `route53` | Hosted zone and records | shared, prod |
| `cloudfront-waf` | CloudFront in front of the gateway, ACM certificate, WAF with rate limit | prod (second pass) |
| `backup` | AWS Backup vault, daily and weekly plan, tag-based selection, copy to the DR vault | prod |
| `dr` | The DR backup vault and the replica bucket | dr |

Modules are consumed by **git tag**, not by path:
`source = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/vpc?ref=v0.2.0"`.
A module change is therefore: merge, tag, then bump `ref` in each env in a separate PR. A module PR can
never accidentally plan or apply an environment.

---

## 4. Design decisions and why

| Decision | Reason |
|---|---|
| One state bucket per account, `use_lockfile = true` | S3-native locking (Terraform 1.10+) removes the DynamoDB table; one less thing to run |
| Terraform pinned to 1.10.5, providers pinned, `.terraform.lock.hcl` committed | Same versions on every laptop and in CI; CI runs `init -lockfile=readonly` so it can never silently upgrade |
| OIDC instead of access keys | Nothing to leak or rotate. The role trust policy names the repo, and the apply role also requires a GitHub Environment and `refs/heads/main` |
| Separate plan and apply roles | PRs and nightly runs only ever hold read access |
| Apply waits for an Environment approval and re-plans | The approver approves a fresh plan, not a stale one from the PR |
| `allowed_account_ids` on every provider | Wrong credentials fail immediately instead of building in the wrong account |
| EKS `authentication_mode = API` | Access is granted by IAM access entries, not by editing `aws-auth` |
| Hand-off to Argo CD | Platform team owns the cluster in Terraform; app teams change workloads through Git |
| Pilot-light DR | Data (backups, S3, secrets, images) is always copied; compute is minimal until needed |

---

## 5. Prerequisites

- **Tools:** Terraform **1.10.5** (`.terraform-version`), AWS CLI v2, `kubectl`, `git`, GitHub CLI (`gh`),
  optionally `tflint`, `trivy`, `checkov`, `pre-commit`.
- **AWS:** at least one account and admin credentials for the one-time bootstrap. For the full platform:
  nonprod, shared and prod accounts (DR lives in the prod account, region `ap-south-2`).
- **GitHub:** the repo, permission to create Environments and required reviewers, and a GitOps repo
  (`Microservices`) containing an `argocd/` path with at least one Application manifest.
- **Domain** (only for shared and prod): a domain you can delegate to Route 53.

---

## 6. Walkthrough

Each phase says what runs, what it creates, how to verify it, and how to undo it.

### Phase 0: replace the placeholders

Edit, per environment you will deploy:

| File | Set |
|---|---|
| `envs/<env>/terraform.tfvars` | `account_id` (12 digits), `account_alias`, `region`, `api_public_access_cidrs`, `cluster_admin_arns`, `gitops_repo_url` |
| `envs/<env>/backend.hcl` | `bucket` (`smartcity-<alias>-tfstate-<account_id>`), `region` |
| `bootstrap/example.tfvars` (copy it per account) | `account_id`, `account_alias`, `region`, `github_org`, `apply_environments` |

> **`api_public_access_cidrs`:** the sample value `203.0.113.0/24` is a documentation range and reaches
> nothing. Put in the address range you and CI will use. GitHub-hosted runners have no fixed range, which
> is why the README lists this as an open point (self-hosted runners are the long-term fix).

**Verify:** `grep -R 000000000000 envs bootstrap` should return nothing for the envs you are deploying.
This also activates CI for that env, because `detect-envs.sh` skips any env that still has the all-zeros ID.

### Phase 1: tag the modules

```
git tag -a vX.Y.Z -m "what changed" && git push origin vX.Y.Z
```
Tags `v0.1.0`, `v0.2.0` and `v0.3.0` already exist. `nonprod` uses `v0.3.0`; `shared`, `prod` and `dr` use
`v0.2.0` and can be moved to `v0.3.0` through their own PRs (see "Known issues" #1 for why a tag bump
matters). **Verify:** `git ls-remote --tags origin`.

### Phase 2: bootstrap each account (once, by an admin)

```
cd bootstrap
cp example.tfvars nonprod.tfvars          # edit values
terraform init
terraform apply -var-file=nonprod.tfvars
```
**Creates:** the KMS key `smartcity-<alias>-tfstate`; the S3 state bucket (versioned, KMS-encrypted,
public access blocked, TLS-only, `prevent_destroy`); the GitHub OIDC provider; the roles
`smartcity-<alias>-tf-plan` and `-tf-apply`.
**Outputs:** `state_bucket`, `state_kms_key_arn`, `plan_role_arn`, `apply_role_arn`.

Then move bootstrap's own state into the new bucket: uncomment the `backend "s3"` block in
`bootstrap/versions.tf` and run `terraform init -migrate-state`.
**Verify:** `aws s3 ls s3://<state_bucket>/bootstrap/` shows `terraform.tfstate`.
**Undo:** the bucket has `prevent_destroy`; removing it is a deliberate manual step.

### Phase 3: wire GitHub

1. Put the `state_bucket` output into `envs/<env>/backend.hcl`.
2. GitHub, Settings, Environments: create `nonprod`, `shared`, `prod`, `dr`. Add **required reviewers**
   (prod and shared are the "Orange" approvers) and restrict **deployment branches to `main`**.
3. In the prod account, bootstrap `apply_environments` must be `["prod", "dr"]`.

**Verify:** the Environments list shows each one with reviewers and a branch rule.

### Phase 4: the nonprod environment

```
cd envs/nonprod
terraform init -backend-config=backend.hcl
terraform plan  -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```
(Or let CI do it: phase 6.) **What gets built, in order:**

1. `kms`: key for EKS secrets and logs.
2. `vpc`: 2 AZs, one NAT, flow logs to an encrypted log group.
3. `eks`: control plane, add-ons, access entries (your admin ARNs get cluster-admin; the plan role gets read-only).
4. `nodegroups`: `general`, 2 to 6 nodes, desired 3.
5. `argocd`: Argo CD chart, then the root Application (depends on the node group so pods can schedule).

Expect roughly 15 to 25 minutes, most of it the EKS control plane and node group.
**Verify:**
```
terraform output kubeconfig_command          # prints: aws eks update-kubeconfig --name smartcity-nonprod ...
aws eks update-kubeconfig --name smartcity-nonprod --region ap-south-1
kubectl get nodes                            # 3 nodes Ready
kubectl -n argocd get pods                   # all Running
kubectl -n argocd get applications           # "root" present
```
Then run `terraform plan` again: it must report **No changes**. That is the idempotency proof.

### Phase 5: Argo CD hand-off

Argo CD syncs the `argocd` path of the GitOps repo, which should define the namespaces (dev, staging)
and platform workloads. **Verify:** `kubectl -n argocd get applications` shows each child app `Synced` and
`Healthy`; `kubectl get ns` shows `dev` and `staging`.
Currently Argo CD has no credentials for a **private** GitOps repo (README open point); use a public
repo for the PoC, or add a repository credential.

### Phase 6: the first change through the pipeline

1. Branch, change one safe thing (for example a node group `desired_size`), open a PR.
2. **CI runs:** fmt, validate, tflint, Trivy, Checkov; then `plan (nonprod)` over OIDC with the read-only
   role, and posts the plan as a PR comment (updated in place on each push).
3. Review the plan. Merge.
4. **`terraform-apply` starts**, pauses at the `nonprod` Environment for approval, then runs a *fresh*
   plan and `apply`.

**Verify:** the PR comment, the approval record in the Actions run, and `kubectl get nodes` reflecting
the change. This single walk-through proves claims 2 and 3.

### Phase 7: prove drift detection

Change something by hand (for example add a tag to the VPC in the console). Run the workflow:
```
gh workflow run drift.yaml
```
**Expected:** the plan exits with code 2, an issue **"Terraform drift detected: nonprod"** is opened
with the plan attached. Revert the change, run it again: the issue is closed automatically.

### Phase 8: negative tests (these are the security proof)

| Try | Expected |
|---|---|
| Assume the apply role from a branch other than `main` | Denied (trust policy) |
| Run `terraform apply` with credentials for a different account | Provider refuses (`allowed_account_ids`) |
| Set `public_access_cidrs = ["0.0.0.0/0"]` | Validation error in the `eks` module |
| Start an apply and reject the Environment approval | Nothing is applied |

### Phase 9: the rest of the platform (optional, order matters)

1. `bootstrap` in each account (nonprod, shared, prod).
2. `shared`: ECR, DNS zone. Delegate the domain to its `zone_name_servers` output.
3. **`dr` before `prod`:** it creates the backup vault and replica bucket that prod copies into.
4. `prod`. Add an NS record for the prod zone in the shared zone.
5. `nonprod` is independent.

Second passes once the pieces exist: in `prod` set `dr_replica_bucket_arn` and `dr_kms_key_arn` (turns on
S3 replication) and `cdn_origin_domain_name` (the gateway load balancer Argo CD creates; this builds
CloudFront + WAF); in `shared` set `dr_region` to replicate images to the DR region.

**DR drill:** scale the DR node group from 1 to the needed size, restore from the backup vault,
and confirm the secrets replicas and replica bucket are readable.

### Teardown

```
cd envs/nonprod && terraform destroy -var-file=terraform.tfvars
```
Delete the Argo CD managed load balancers first if any exist, or destroy can hang on the VPC. The state
bucket is protected by `prevent_destroy`; remove it by hand only when you are sure.

**Cost warning:** running nonprod costs roughly USD 300 to 400 per month (EKS control plane, three
`m6i.large` nodes, a NAT gateway, logs). That figure is an estimate; check the AWS pricing calculator,
and destroy the environment when the PoC is done.

---

## 7. How CI works

| Workflow | Trigger | What it does |
|---|---|---|
| `pr.yaml` | pull request to `main` | **static** job (fmt, validate every module, tflint, Trivy, Checkov), then per changed env: `validate`, `plan`, comment on the PR |
| `apply.yaml` | push to `main` | per changed env, **one at a time**: wait for the Environment approval, fresh `plan`, `apply`. A concurrency group stops two applies running together |
| `drift.yaml` | nightly 21:30 UTC, or manual | `plan -detailed-exitcode` for every env. Exit 2 opens or updates a labelled issue; exit 0 closes it; exit 1 fails the job |

- **`tf-setup`** (composite action): reads `account_id`, `account_alias` and `region` from the env's
  `terraform.tfvars`, installs the pinned Terraform, assumes `smartcity-<alias>-tf-<plan|apply>` through
  OIDC, runs `init` with a read-only lock file, and removes the temporary git credential afterwards.
- **`detect-envs.sh`** decides which envs run. `all` returns every env; `diff <base>` returns the envs whose
  files changed, or all of them if a module, the Terraform version or the CI config changed. An env is
  skipped if it has no `backend.hcl` **or if `account_id` is still the all-zeros placeholder**.
  That last rule is why every job is skipped today and the nightly run is green.

---

## 8. Security model

- **No long-lived credentials.** GitHub OIDC only; the git credential for fetching modules is removed after `init`.
- **Least privilege per purpose.** Plan role is read-only. Apply role is gated by a GitHub Environment and `main`.
- **Encryption everywhere.** State, EKS secrets and logs, flow logs, ECR (AES256, by design), S3, backups, Secrets Manager.
- **Guard rails in code.** `allowed_account_ids`, EKS endpoint rejects `0.0.0.0/0`, immutable ECR tags, TLS-only state bucket.
- **Supply chain.** Pinned providers and actions, committed lock files, Trivy and Checkov in CI; the service pipeline in
  `docs/ci-workflows` scans images before pushing and signs them with cosign.

---

## 9. Known issues and open points (found while preparing this PoC)

1. **~~Nonprod cannot `init` after the helm 3 upgrade~~ (resolved in PR #22).** `envs/nonprod` pins helm
   `~> 3.0` (PR #16), but it loaded `modules/argocd` from tag `v0.1.0`, which requires helm `< 3.0`, so no
   provider version satisfied both. Fixed by tagging **`v0.3.0`** (argocd module accepts helm `< 4.0`),
   moving all five nonprod module refs to it, and regenerating `envs/nonprod/.terraform.lock.hcl`
   (helm 3.3.0). Verified locally with Terraform 1.10.5: `init -upgrade` and `validate` pass. CI could not
   prove it, because nonprod is skipped while its `account_id` is a placeholder, so **the first real
   `plan` is the final confirmation**. `shared`, `prod` and `dr` stay on `v0.2.0` and helm 2.x. Moving
   nonprod from `v0.1.0` to `v0.3.0` also pulls in the module changes made between those tags, which the
   first plan will show.
2. **Placeholders everywhere.** Account IDs, bucket names, the API CIDR and `YOUR_ORG` in the reference pipeline.
3. **Checkov reports 46 findings on `main`** (mostly module sources not pinned by commit hash), so the
   `fmt / validate / tflint / security` check is red on every PR. Either pin or suppress them deliberately.
4. **EKS API endpoint is public**, restricted by CIDR, with a Trivy exception that expires **2027-03-31**.
   Prod must move to a private endpoint with self-hosted runners before then.
5. **Apply role is `AdministratorAccess`.** Narrow it or add a permissions boundary once the resource set settles.
6. **Argo CD has no credential for a private GitOps repo.**
7. **README mentions `bootstrap/<alias>.tfvars`;** the repo ships `bootstrap/example.tfvars`. Copy it per account.

---

## 10. Success checklist

- [ ] Bootstrap applied; state migrated; `plan_role_arn` and `apply_role_arn` exist
- [ ] `nonprod` applied; `kubectl get nodes` shows the nodes Ready
- [ ] Second `terraform plan` shows **No changes**
- [ ] Argo CD running; `root` and child apps Synced and Healthy
- [ ] A PR produced a plan comment; the merge waited for approval and applied
- [ ] Negative tests in phase 8 behaved as expected
- [ ] A manual change produced a drift issue, and reverting it closed the issue
- [ ] (Optional) shared, dr and prod applied in the documented order
- [ ] Environment destroyed, or its cost accepted
