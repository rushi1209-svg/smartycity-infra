provider "aws" {
  # allowed_account_ids is a safety guard: fail fast on credentials from any other account.
  region              = var.region
  allowed_account_ids = [var.account_id]
  default_tags {
    tags = {
      Project     = "smartcity"
      Environment = local.env
      ManagedBy   = "terraform"
      Repo        = "smartcity-infra"
    }
  }
}

# The helm provider talks to the cluster Terraform just created.
provider "helm" {
  kubernetes = {
    host                   = module.eks.endpoint
    cluster_ca_certificate = base64decode(module.eks.certificate_authority_data)
    exec = {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args        = ["eks", "get-token", "--cluster-name", module.eks.name, "--region", var.region]
    }
  }
}
