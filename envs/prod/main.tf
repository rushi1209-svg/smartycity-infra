# prod: ONE highly-available cluster (3 AZs, NAT per AZ). Bump the module ?ref= tags deliberately.
# DR (envs/dr) lives in the DR region of this same account; apply envs/dr FIRST so prod can
# point its backup copies and S3 replication at it.
data "aws_availability_zones" "available" {
  #checkov:skip=CKV_AWS_394:Zone names or IDs would tie the config to one region.
  state = "available"
}

locals {
  env  = "prod"
  name = "smartcity-${local.env}"
  azs  = slice(data.aws_availability_zones.available.names, 0, 3)

  plan_role_arn = "arn:aws:iam::${var.account_id}:role/smartcity-${var.account_alias}-tf-plan"

  # Deterministic: envs/dr names its vault "smartcity-dr-vault".
  dr_vault_arn = "arn:aws:backup:${var.dr_region}:${var.account_id}:backup-vault:smartcity-dr-vault"
}

module "kms" {
  source                = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/kms?ref=v0.2.0"
  alias                 = "${local.name}-eks"
  description           = "EKS secrets and log encryption (${local.env})"
  allow_cloudwatch_logs = true
}

module "data_kms" {
  source                = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/kms?ref=v0.2.0"
  alias                 = "${local.name}-data"
  description           = "Secrets, S3 and backup vault encryption (${local.env})"
  allow_cloudwatch_logs = true
}

module "vpc" {
  source             = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/vpc?ref=v0.2.0"
  name               = local.name
  cidr               = var.vpc_cidr
  azs                = local.azs
  single_nat_gateway = false # prod: one NAT per AZ
  cluster_name       = local.name
  kms_key_arn        = module.kms.key_arn
}

module "eks" {
  source                 = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/eks?ref=v0.2.0"
  name                   = local.name
  kubernetes_version     = var.kubernetes_version
  subnet_ids             = module.vpc.private_subnet_ids
  secrets_kms_key_arn    = module.kms.key_arn
  logs_kms_key_arn       = module.kms.key_arn
  endpoint_public_access = true
  public_access_cidrs    = var.api_public_access_cidrs
  admin_principal_arns   = var.cluster_admin_arns
  viewer_principal_arns  = [local.plan_role_arn]
}

module "nodegroups" {
  source       = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/nodegroups?ref=v0.2.0"
  cluster_name = module.eks.name
  subnet_ids   = module.vpc.private_subnet_ids
  node_groups = {
    general = {
      instance_types = ["m6i.xlarge"]
      min_size       = 3
      max_size       = 12
      desired_size   = 3
      labels         = { workload = "general" }
    }
  }
}

# Hand-off to GitOps. After this, Argo CD owns everything inside the cluster.
module "argocd" {
  source                 = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/argocd?ref=v0.2.0"
  gitops_repo_url        = var.gitops_repo_url
  gitops_path            = var.gitops_path
  gitops_target_revision = var.gitops_target_revision

  depends_on = [module.nodegroups]
}

module "secrets" {
  source          = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/secrets?ref=v0.2.0"
  name_prefix     = "smartcity/${local.env}"
  secrets         = var.secret_names
  kms_key_arn     = module.data_kms.key_arn
  replica_regions = [var.dr_region]
  cluster_name    = module.eks.name

  depends_on = [module.nodegroups]
}

module "app_data" {
  source              = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/s3?ref=v0.2.0"
  bucket_name         = "${local.name}-app-data-${var.account_id}"
  kms_key_arn         = module.data_kms.key_arn
  replica_bucket_arn  = var.dr_replica_bucket_arn
  replica_kms_key_arn = var.dr_kms_key_arn
}

module "backup" {
  source                     = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/backup?ref=v0.2.0"
  name                       = local.name
  kms_key_arn                = module.data_kms.key_arn
  copy_destination_vault_arn = local.dr_vault_arn
}

module "dns" {
  source    = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/route53?ref=v0.2.0"
  zone_name = var.domain_name
}

# Created in a second pass, once Argo CD has deployed the gateway and its load balancer exists.
module "edge" {
  count  = var.cdn_origin_domain_name == null ? 0 : 1
  source = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/cloudfront-waf?ref=v0.2.0"
  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }
  name               = local.name
  domain_names       = var.cdn_domain_names
  zone_id            = module.dns.zone_id
  origin_domain_name = var.cdn_origin_domain_name
}
