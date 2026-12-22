variable "alias" {
  description = "Alias name without the alias/ prefix."
  type        = string
}

variable "description" {
  type = string
}

variable "deletion_window_in_days" {
  type    = number
  default = 30
}

variable "allow_cloudwatch_logs" {
  description = "Let CloudWatch Logs in this region use the key (log groups, VPC flow logs, EKS logs)."
  type        = bool
  default     = false
}

variable "tags" {
  type    = map(string)
  default = {}
}
