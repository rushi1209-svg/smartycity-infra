# --- placeholders: fill in when the account and region plan are decided ---
region        = "ap-south-1"
account_id    = "000000000000"
account_alias = "nonprod"

kubernetes_version = "1.31"
vpc_cidr           = "10.10.0.0/16"

# Who may reach the public EKS endpoint. GitHub-hosted runners have no fixed range:
# until self-hosted runners exist in the shared account this must be widened for CI.
api_public_access_cidrs = ["203.0.113.0/24"]

# Platform-team SSO role ARNs with cluster-admin (not the Terraform apply role).
cluster_admin_arns = []

gitops_repo_url = "https://github.com/YOUR_GITHUB_ORG/YOUR_GITOPS_REPO.git"
gitops_path     = "argocd"
