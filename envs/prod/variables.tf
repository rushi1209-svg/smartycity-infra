variable "region" {
  description = "Primary AWS region for prod."
  type        = string
}

variable "dr_region" {
  description = "Disaster-recovery AWS region that data is replicated to."
  type        = string
}

variable "account_id" {
  description = "Safety guard: the aws provider refuses any other account."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "account_id must be a 12-digit AWS account ID."
  }
}

variable "account_alias" {
  description = "Prefix of the bootstrap-created CI roles (smartcity-<alias>-tf-plan)."
  type        = string
}

variable "kubernetes_version" {
  description = "EKS control-plane Kubernetes version, e.g. 1.31."
  type        = string

  validation {
    condition     = can(regex("^1\\.[0-9]+$", var.kubernetes_version))
    error_message = "kubernetes_version must look like \"1.31\" (major.minor only)."
  }
}

variable "vpc_cidr" {
  description = "CIDR block of the prod VPC."
  type        = string

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block, e.g. 10.20.0.0/16."
  }
}

variable "api_public_access_cidrs" {
  description = "CIDR ranges allowed to reach the public EKS API endpoint."
  type        = list(string)
}

variable "cluster_admin_arns" {
  description = "IAM principal ARNs granted cluster-admin on the EKS cluster."
  type        = list(string)
  default     = []
}

variable "gitops_repo_url" {
  description = "Git repository Argo CD syncs from."
  type        = string
}

variable "gitops_path" {
  description = "Path inside the GitOps repository that Argo CD watches."
  type        = string
}

variable "gitops_target_revision" {
  description = "Branch, tag or commit of the GitOps repository to track."
  type        = string
  default     = "main"
}

variable "secret_names" {
  description = "Secrets Manager entries (values are set out-of-band)."
  type        = list(string)
  default     = []
}

variable "domain_name" {
  description = "Public zone for prod, e.g. prod.smartcity.example.com (delegate it from the shared zone)."
  type        = string
}

variable "cdn_domain_names" {
  description = "Hostnames served through CloudFront + WAF."
  type        = list(string)
}

variable "cdn_origin_domain_name" {
  description = "Gateway load balancer DNS name (exists only after Argo CD deploys Kong). null = no CloudFront yet."
  type        = string
  default     = null
}

variable "dr_replica_bucket_arn" {
  description = "DR replica bucket (output of envs/dr). null = no S3 replication yet."
  type        = string
  default     = null
}

variable "dr_kms_key_arn" {
  description = "DR data key (output of envs/dr), used for replicated objects."
  type        = string
  default     = null
}
