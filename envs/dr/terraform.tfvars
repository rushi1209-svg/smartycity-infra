# --- placeholders: same account as prod, different region ---
region        = "ap-south-2"
account_id    = "000000000000"
account_alias = "prod"

kubernetes_version = "1.31"
vpc_cidr           = "10.30.0.0/16"

api_public_access_cidrs = ["203.0.113.0/24"]
cluster_admin_arns      = []

gitops_repo_url = "https://github.com/YOUR_GITHUB_ORG/YOUR_GITOPS_REPO.git"
gitops_path     = "argocd"
