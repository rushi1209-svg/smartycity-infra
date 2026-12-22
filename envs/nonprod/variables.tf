variable "region" {
  type = string
}

variable "account_id" {
  description = "Safety guard: the aws provider refuses any other account."
  type        = string
}

variable "account_alias" {
  description = "Prefix of the bootstrap-created CI roles (smartcity-<alias>-tf-plan)."
  type        = string
}

variable "kubernetes_version" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "api_public_access_cidrs" {
  type = list(string)
}

variable "cluster_admin_arns" {
  type    = list(string)
  default = []
}

variable "gitops_repo_url" {
  type = string
}

variable "gitops_path" {
  type = string
}

variable "gitops_target_revision" {
  type    = string
  default = "main"
}
