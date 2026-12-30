# shared: the account that owns what every environment consumes: container images (ECR),
# the public DNS zone and build artifacts. No cluster lives here.
locals {
  env  = "shared"
  name = "smartcity-${local.env}"
}

module "kms" {
  source                = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/kms?ref=1de27a17c3c2115a7a14f3f040b4568707deb0a7" # v0.2.0
  alias                 = "${local.name}-data"
  description           = "Shared account data key (artifacts)"
  allow_cloudwatch_logs = true
}

# AES256 (not a CMK) on purpose: workload accounts pull cross-account, which keeps pulls simple.
module "ecr" {
  source           = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/ecr?ref=1de27a17c3c2115a7a14f3f040b4568707deb0a7" # v0.2.0
  repositories     = var.ecr_repositories
  pull_account_ids = var.ecr_pull_account_ids
  replication_destinations = var.dr_region == null ? [] : [{
    region      = var.dr_region
    registry_id = var.account_id
  }]
}

module "dns" {
  source    = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/route53?ref=1de27a17c3c2115a7a14f3f040b4568707deb0a7" # v0.2.0
  zone_name = var.domain_name
}

module "artifacts" {
  source      = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/s3?ref=1de27a17c3c2115a7a14f3f040b4568707deb0a7" # v0.2.0
  bucket_name = "${local.name}-artifacts-${var.account_id}"
  kms_key_arn = module.kms.key_arn
}
