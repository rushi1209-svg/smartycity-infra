terraform {
  required_version = ">= 1.10.5, < 1.11"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.80"
    }
  }

  backend "s3" {
    # bucket / key / region come from backend.hcl (terraform init -backend-config=backend.hcl)
  }
}
