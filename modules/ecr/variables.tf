variable "name_prefix" {
  description = "Repositories are named <name_prefix>/<repository>."
  type        = string
  default     = "smartcity"
}

variable "repositories" {
  description = "One ECR repository per microservice."
  type        = list(string)
}

variable "kms_key_arn" {
  description = "CMK for repository encryption. null = AES256 (use null if other accounts must pull)."
  type        = string
  default     = null
}

variable "image_tag_mutability" {
  description = "MUTABLE or IMMUTABLE. IMMUTABLE stops a deployed tag from being overwritten."
  type        = string
  default     = "IMMUTABLE"
}

variable "keep_last_images" {
  description = "Number of images kept per repository. Older images expire."
  type        = number
  default     = 30
}

variable "untagged_expire_days" {
  description = "Days after push that untagged images expire."
  type        = number
  default     = 7
}

variable "pull_account_ids" {
  description = "AWS accounts (nonprod, prod, ...) allowed to pull images."
  type        = list(string)
  default     = []
}

variable "replication_destinations" {
  description = "Registry-level cross-region replication, e.g. to the DR region."
  type = list(object({
    region      = string
    registry_id = string
  }))
  default = []
}

variable "tags" {
  description = "Tags applied to every resource the module creates."
  type        = map(string)
  default     = {}
}
