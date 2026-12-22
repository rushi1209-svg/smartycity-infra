# --- placeholders: fill in when the account and region plan are decided ---
region        = "ap-south-1"
dr_region     = "ap-south-2"
account_id    = "000000000000"
account_alias = "prod"

kubernetes_version = "1.31"
vpc_cidr           = "10.20.0.0/16"

# Who may reach the public EKS endpoint (widen for CI until self-hosted runners exist).
api_public_access_cidrs = ["203.0.113.0/24"]

# Platform-team SSO role ARNs with cluster-admin (not the Terraform apply role).
cluster_admin_arns = []

gitops_repo_url = "https://github.com/YOUR_GITHUB_ORG/YOUR_GITOPS_REPO.git"
gitops_path     = "argocd"

# Secret names under smartcity/prod/ (values are set out-of-band).
secret_names = []

domain_name      = "prod.smartcity.example.com"
cdn_domain_names = ["api.prod.smartcity.example.com"]

# Second pass: set after Kong's load balancer exists.
cdn_origin_domain_name = null

# Second pass: set from `terraform output` of envs/dr once it is applied.
dr_replica_bucket_arn = null
dr_kms_key_arn        = null
