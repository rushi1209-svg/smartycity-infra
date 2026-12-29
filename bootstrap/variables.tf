variable "region" {
  description = "AWS region of the state bucket, KMS key and CI roles."
  type        = string
}

variable "account_id" {
  description = "Guard: the provider refuses to run against any other account."
  type        = string
}

variable "account_alias" {
  description = "nonprod | prod | shared. Used in bucket and role names."
  type        = string
}

variable "github_org" {
  description = "GitHub organization or user that owns the repository trusted by the CI roles."
  type        = string
}

variable "github_repo" {
  description = "Repository whose workflows may assume the CI roles."
  type        = string
  default     = "smartycity-infra"
}

variable "apply_environments" {
  description = "GitHub Environments that deploy to this account, e.g. [\"prod\", \"dr\"]."
  type        = list(string)
}

variable "create_oidc_provider" {
  description = "false if the account already has the GitHub OIDC provider."
  type        = bool
  default     = true
}
