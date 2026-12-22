variable "github_org" {
  type = string
}

variable "github_repo" {
  type    = string
  default = "smartycity-infra"
}

variable "name_prefix" {
  description = "Role name prefix, e.g. smartcity-nonprod. CI derives role ARNs from it."
  type        = string
}

variable "create_oidc_provider" {
  description = "false if the account already has the GitHub OIDC provider."
  type        = bool
  default     = true
}

variable "apply_environments" {
  description = "GitHub Environments allowed to assume the apply role (e.g. [\"nonprod\"] or [\"prod\", \"dr\"])."
  type        = list(string)
}

variable "require_main_ref" {
  description = "Also require the OIDC ref claim to be refs/heads/main. Verify your AWS partition supports the ref condition key; the GitHub Environment deployment-branch rule is the second lock."
  type        = bool
  default     = true
}

variable "state_bucket_arn" {
  type = string
}

variable "state_kms_key_arn" {
  type = string
}

variable "plan_policy_arns" {
  type    = list(string)
  default = ["arn:aws:iam::aws:policy/ReadOnlyAccess"]
}

variable "apply_policy_arns" {
  description = "Rights of the apply role. AdministratorAccess to start; narrow once the resource set is stable."
  type        = list(string)
  default     = ["arn:aws:iam::aws:policy/AdministratorAccess"]
}

variable "apply_permissions_boundary_arn" {
  type    = string
  default = null
}

variable "tags" {
  type    = map(string)
  default = {}
}
