variable "alias" {
  description = "Alias name without the alias/ prefix."
  type        = string
}

variable "description" {
  description = "Description stored on the key."
  type        = string
}

variable "deletion_window_in_days" {
  description = "Days between deleting the key and its destruction (7 to 30)."
  type        = number
  default     = 30
}

variable "allow_cloudwatch_logs" {
  description = "Let CloudWatch Logs in this region use the key (log groups, VPC flow logs, EKS logs)."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to every resource the module creates."
  type        = map(string)
  default     = {}
}
