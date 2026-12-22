variable "region" {
  description = "The DR region (ap-south-2)."
  type        = string
}

variable "account_id" {
  description = "Safety guard: same account as prod."
  type        = string
}

variable "account_alias" {
  description = "Prefix of the bootstrap-created CI roles in the prod account (smartcity-prod-tf-plan)."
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
