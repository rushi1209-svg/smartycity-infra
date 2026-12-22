# Run ONCE per AWS account by a human administrator. Creates what the pipeline itself
# needs: the encrypted, versioned S3 state bucket (S3-native locking, no DynamoDB),
# its KMS key, and the GitHub OIDC plan/apply roles.
provider "aws" {
  region              = var.region
  allowed_account_ids = [var.account_id]
  default_tags {
    tags = { Project = "smartcity", ManagedBy = "terraform", Stack = "bootstrap" }
  }
}

module "state_kms" {
  source      = "../modules/kms"
  alias       = "smartcity-${var.account_alias}-tfstate"
  description = "Terraform state encryption (${var.account_alias})"
}

resource "aws_s3_bucket" "state" {
  bucket = "smartcity-${var.account_alias}-tfstate-${var.account_id}"
  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "state" {
  bucket = aws_s3_bucket.state.id
  rule {
    bucket_key_enabled = true
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = module.state_kms.key_arn
    }
  }
}

resource "aws_s3_bucket_public_access_block" "state" {
  bucket                  = aws_s3_bucket.state.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "state" {
  bucket = aws_s3_bucket.state.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "state" {
  bucket = aws_s3_bucket.state.id
  rule {
    id     = "expire-old-versions"
    status = "Enabled"
    filter {}
    noncurrent_version_expiration {
      noncurrent_days = 90
    }
    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

data "aws_iam_policy_document" "state_bucket" {
  statement {
    sid       = "DenyInsecureTransport"
    effect    = "Deny"
    actions   = ["s3:*"]
    resources = [aws_s3_bucket.state.arn, "${aws_s3_bucket.state.arn}/*"]
    principals {
      type        = "*"
      identifiers = ["*"]
    }
    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "state" {
  bucket = aws_s3_bucket.state.id
  policy = data.aws_iam_policy_document.state_bucket.json
}

module "github_roles" {
  source               = "../modules/github-oidc-roles"
  github_org           = var.github_org
  github_repo          = var.github_repo
  name_prefix          = "smartcity-${var.account_alias}"
  create_oidc_provider = var.create_oidc_provider
  apply_environments   = var.apply_environments
  state_bucket_arn     = aws_s3_bucket.state.arn
  state_kms_key_arn    = module.state_kms.key_arn
}
