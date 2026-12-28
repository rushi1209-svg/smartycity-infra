variable "region" {
  description = "AWS region the shared environment is deployed to."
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

variable "ecr_repositories" {
  description = "One repository per microservice."
  type        = list(string)
}

variable "ecr_pull_account_ids" {
  description = "Workload accounts (nonprod, prod) allowed to pull images."
  type        = list(string)
}

variable "dr_region" {
  description = "Replicate images to this region. null = no replication."
  type        = string
  default     = null
}

variable "domain_name" {
  description = "Public apex zone, e.g. smartcity.example.com."
  type        = string
}
