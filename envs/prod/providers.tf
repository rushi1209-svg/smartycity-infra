provider "aws" {
  region              = var.region
  allowed_account_ids = [var.account_id]
  default_tags {
    tags = {
      Project     = "smartcity"
      Environment = local.env
      ManagedBy   = "terraform"
      Repo        = "smartycity-infra"
    }
  }
}

# CloudFront certificates and CloudFront-scoped WAF must live in us-east-1.
provider "aws" {
  alias               = "us_east_1"
  region              = "us-east-1"
  allowed_account_ids = [var.account_id]
  default_tags {
    tags = {
      Project     = "smartcity"
      Environment = local.env
      ManagedBy   = "terraform"
      Repo        = "smartycity-infra"
    }
  }
}

provider "helm" {
  kubernetes {
    host                   = module.eks.endpoint
    cluster_ca_certificate = base64decode(module.eks.certificate_authority_data)
    exec {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args        = ["eks", "get-token", "--cluster-name", module.eks.name, "--region", var.region]
    }
  }
}
