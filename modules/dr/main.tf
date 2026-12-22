# The DR region's "landing zone" for data: a key, a backup vault that receives cross-region
# copies from prod, and a bucket that receives S3 replication. Assumes DR runs in the SAME
# AWS account as prod (separate region and state); a different account would also need
# cross-account KMS and vault policies.
module "kms" {
  source                = "../kms"
  alias                 = "${var.name}-data"
  description           = "DR data key (backup vault, replicated objects)"
  allow_cloudwatch_logs = true
  tags                  = var.tags
}

resource "aws_backup_vault" "this" {
  name        = "${var.name}-vault"
  kms_key_arn = module.kms.key_arn
  tags        = var.tags
}

module "replica_bucket" {
  source      = "../s3"
  bucket_name = var.replica_bucket_name
  kms_key_arn = module.kms.key_arn
  versioning  = true
  tags        = var.tags
}
