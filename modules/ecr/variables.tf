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
  type    = string
  default = "IMMUTABLE"
}

variable "keep_last_images" {
  type    = number
  default = 30
}

variable "untagged_expire_days" {
  type    = number
  default = 7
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
  type    = map(string)
  default = {}
}
