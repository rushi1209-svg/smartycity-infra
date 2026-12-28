variable "region" {
  description = "AWS region the nonprod environment is deployed to."
  type        = string

  validation {
    condition     = can(regex("^[a-z]{2}-[a-z]+-[0-9]$", var.region))
    error_message = "region must look like an AWS region, e.g. ap-south-1."
  }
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

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.account_alias))
    error_message = "account_alias may only contain lowercase letters, digits and hyphens."
  }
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
  description = "CIDR block of the nonprod VPC."
  type        = string

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block, e.g. 10.10.0.0/16."
  }
}

variable "api_public_access_cidrs" {
  description = "CIDR ranges allowed to reach the public EKS API endpoint."
  type        = list(string)

  validation {
    condition     = alltrue([for c in var.api_public_access_cidrs : can(cidrhost(c, 0))])
    error_message = "Every entry in api_public_access_cidrs must be a valid IPv4 CIDR block."
  }
}

variable "cluster_admin_arns" {
  description = "IAM principal ARNs granted cluster-admin on the EKS cluster."
  type        = list(string)
  default     = []
}

variable "gitops_repo_url" {
  description = "Git repository Argo CD syncs from."
  type        = string

  validation {
    condition     = can(regex("^https://", var.gitops_repo_url))
    error_message = "gitops_repo_url must be an https:// URL."
  }
}

variable "gitops_path" {
  description = "Path inside the GitOps repository that Argo CD watches."
  type        = string

  validation {
    condition     = length(trimspace(var.gitops_path)) > 0
    error_message = "gitops_path must not be empty."
  }
}

variable "gitops_target_revision" {
  description = "Branch, tag or commit of the GitOps repository to track."
  type        = string
  default     = "main"
}
