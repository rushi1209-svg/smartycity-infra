variable "region" {
  type = string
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
  type = string
}

variable "github_repo" {
  type    = string
  default = "smartycity-infra"
}

variable "apply_environments" {
  description = "GitHub Environments that deploy to this account, e.g. [\"prod\", \"dr\"]."
  type        = list(string)
}

variable "create_oidc_provider" {
  type    = bool
  default = true
}
