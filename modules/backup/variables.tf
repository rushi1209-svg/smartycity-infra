variable "name" {
  description = "Name prefix for the vault, plan and IAM role."
  type        = string
}

variable "kms_key_arn" {
  description = "CMK that encrypts the vault."
  type        = string
}

variable "backup_tag_key" {
  description = "Resources carrying this tag (value backup_tag_value) are backed up."
  type        = string
  default     = "backup"
}

variable "backup_tag_value" {
  description = "Tag value that marks a resource for backup."
  type        = string
  default     = "true"
}

variable "daily_retention_days" {
  description = "Days a daily recovery point is kept before it is deleted."
  type        = number
  default     = 35
}

variable "weekly_retention_days" {
  description = "Days a weekly recovery point is kept before it is deleted."
  type        = number
  default     = 120
}

variable "copy_destination_vault_arn" {
  description = "Vault in the DR region that receives a copy of every recovery point. null = no copy."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to every resource the module creates."
  type        = map(string)
  default     = {}
}
