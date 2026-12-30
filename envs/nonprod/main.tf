# nonprod: ONE cluster hosting the dev and staging namespaces (namespaces themselves are
# created by Argo CD, not Terraform). Bump the module ?ref= commits deliberately.
data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  env  = "nonprod"
  name = "smartcity-${local.env}"
  azs  = slice(data.aws_availability_zones.available.names, 0, 2)

  plan_role_arn = "arn:aws:iam::${var.account_id}:role/smartcity-${var.account_alias}-tf-plan"
}

module "kms" {
  source                = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/kms?ref=1676f45c80dd54bba51850fdb72ed37a0e4ee2c9" # v0.3.0
  alias                 = "${local.name}-eks"
  description           = "EKS secrets and log encryption (${local.env})"
  allow_cloudwatch_logs = true
}

module "vpc" {
  source             = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/vpc?ref=1676f45c80dd54bba51850fdb72ed37a0e4ee2c9" # v0.3.0
  name               = local.name
  cidr               = var.vpc_cidr
  azs                = local.azs
  single_nat_gateway = true # nonprod: cost over AZ-resilient egress
  cluster_name       = local.name
  kms_key_arn        = module.kms.key_arn
}

module "eks" {
  source                 = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/eks?ref=1676f45c80dd54bba51850fdb72ed37a0e4ee2c9" # v0.3.0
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

# One general-purpose group serves the dev and staging namespaces; raise max_size
# before adding more groups.
module "nodegroups" {
  source       = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/nodegroups?ref=1676f45c80dd54bba51850fdb72ed37a0e4ee2c9" # v0.3.0
  cluster_name = module.eks.name
  subnet_ids   = module.vpc.private_subnet_ids
  node_groups = {
    general = {
      instance_types = ["m6i.large"]
      min_size       = 2
      max_size       = 6
      desired_size   = 3
      labels         = { workload = "general" }
    }
  }
}

# Hand-off to GitOps. After this, Argo CD owns everything inside the cluster.
module "argocd" {
  source                 = "git::https://github.com/rushi1209-svg/smartycity-infra.git//modules/argocd?ref=1676f45c80dd54bba51850fdb72ed37a0e4ee2c9" # v0.3.0
  gitops_repo_url        = var.gitops_repo_url
  gitops_path            = var.gitops_path
  gitops_target_revision = var.gitops_target_revision

  depends_on = [module.nodegroups]
}
