# dr: pilot-light copy of prod in the DR region of the prod account. The cluster runs with a
# minimal node group (scale it up on failover); data lands here via backup copies, S3
# replication and Secrets Manager replicas created from envs/prod. Apply this env BEFORE prod.
data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  env  = "dr"
  name = "smartcity-${local.env}"
  azs  = slice(data.aws_availability_zones.available.names, 0, 2)

  plan_role_arn = "arn:aws:iam::${var.account_id}:role/smartcity-${var.account_alias}-tf-plan"
}

module "kms" {
  source                = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/kms?ref=1de27a17c3c2115a7a14f3f040b4568707deb0a7" # v0.2.0
  alias                 = "${local.name}-eks"
  description           = "EKS secrets and log encryption (${local.env})"
  allow_cloudwatch_logs = true
}

module "dr" {
  source              = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/dr?ref=1de27a17c3c2115a7a14f3f040b4568707deb0a7" # v0.2.0
  name                = local.name
  replica_bucket_name = "smartcity-prod-app-data-dr-${var.account_id}"
}

module "vpc" {
  source             = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/vpc?ref=1de27a17c3c2115a7a14f3f040b4568707deb0a7" # v0.2.0
  name               = local.name
  cidr               = var.vpc_cidr
  azs                = local.azs
  single_nat_gateway = true # pilot light: cost over AZ-resilient egress
  cluster_name       = local.name
  kms_key_arn        = module.kms.key_arn
}

module "eks" {
  source                 = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/eks?ref=1de27a17c3c2115a7a14f3f040b4568707deb0a7" # v0.2.0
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

# Pilot light: one small node (CoreDNS and the add-ons need at least one). Raise on failover.
module "nodegroups" {
  source       = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/nodegroups?ref=1de27a17c3c2115a7a14f3f040b4568707deb0a7" # v0.2.0
  cluster_name = module.eks.name
  subnet_ids   = module.vpc.private_subnet_ids
  node_groups = {
    general = {
      instance_types = ["m6i.large"]
      min_size       = 1
      max_size       = 12
      desired_size   = 1
      labels         = { workload = "general" }
    }
  }
}

module "argocd" {
  source                 = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/argocd?ref=1de27a17c3c2115a7a14f3f040b4568707deb0a7" # v0.2.0
  gitops_repo_url        = var.gitops_repo_url
  gitops_path            = var.gitops_path
  gitops_target_revision = var.gitops_target_revision

  depends_on = [module.nodegroups]
}

# The secrets themselves are REPLICAS created from envs/prod; DR only needs the reader role.
module "secrets" {
  source       = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/secrets?ref=1de27a17c3c2115a7a14f3f040b4568707deb0a7" # v0.2.0
  name_prefix  = "smartcity/prod"
  secrets      = []
  role_name    = "smartcity-dr-external-secrets"
  cluster_name = module.eks.name

  depends_on = [module.nodegroups]
}
