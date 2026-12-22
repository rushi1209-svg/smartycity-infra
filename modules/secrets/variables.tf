variable "name_prefix" {
  description = "Secrets are named <name_prefix>/<secret>, e.g. smartcity/prod."
  type        = string
}

variable "secrets" {
  description = "Secret names to create (values are set out-of-band, never in Terraform)."
  type        = list(string)
  default     = []
}

variable "kms_key_arn" {
  description = "CMK for the secrets. null = aws/secretsmanager."
  type        = string
  default     = null
}

variable "replica_regions" {
  description = "Regions to replicate the secrets to (the DR region)."
  type        = list(string)
  default     = []
}

variable "recovery_window_in_days" {
  type    = number
  default = 30
}

variable "create_eso_role" {
  description = "Create the External Secrets Operator IAM role and its Pod Identity association."
  type        = bool
  default     = true
}

variable "cluster_name" {
  description = "EKS cluster for the Pod Identity association. Required when create_eso_role."
  type        = string
  default     = null
}

variable "eso_namespace" {
  type    = string
  default = "external-secrets"
}

variable "eso_service_account" {
  type    = string
  default = "external-secrets"
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "role_name" {
  description = "Override the ESO role name (needed when two envs in one account use the same name_prefix)."
  type        = string
  default     = null
}
