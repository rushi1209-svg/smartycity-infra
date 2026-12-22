variable "bucket_name" {
  type = string
}

variable "kms_key_arn" {
  description = "CMK for SSE-KMS. null = SSE-S3 (AES256)."
  type        = string
  default     = null
}

variable "versioning" {
  type    = bool
  default = true
}

variable "force_destroy" {
  type    = bool
  default = false
}

variable "noncurrent_expiration_days" {
  type    = number
  default = 90
}

variable "replica_bucket_arn" {
  description = "Destination bucket for cross-region replication (must be versioned). null = no replication."
  type        = string
  default     = null
}

variable "replica_kms_key_arn" {
  description = "CMK in the destination region for replicated objects. Required with replica_bucket_arn when kms_key_arn is set."
  type        = string
  default     = null
}

variable "tags" {
  type    = map(string)
  default = {}
}
