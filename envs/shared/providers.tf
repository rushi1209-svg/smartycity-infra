provider "aws" {
  region              = var.region
  allowed_account_ids = [var.account_id]
  default_tags {
    tags = {
      Project     = "smartcity"
      Environment = local.env
      Account     = var.account_alias
      ManagedBy   = "terraform"
      Repo        = "smartycity-infra"
    }
  }
}
