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
