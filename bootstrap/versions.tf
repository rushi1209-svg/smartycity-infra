terraform {
  required_version = ">= 1.10.5, < 1.11"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.80"
    }
  }

  # Step 1: apply with local state. Step 2: uncomment, then
  #   terraform init -migrate-state -backend-config=<your bucket values>
  # backend "s3" {
  #   bucket       = "smartcity-<alias>-tfstate-<account_id>"
  #   key          = "bootstrap/terraform.tfstate"
  #   region       = "<region>"
  #   encrypt      = true
  #   use_lockfile = true
  # }
}
