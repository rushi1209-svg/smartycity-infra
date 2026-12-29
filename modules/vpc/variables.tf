variable "name" {
  description = "Name prefix for the VPC, subnets, NAT gateways and route tables."
  type        = string
}

variable "cidr" {
  description = "Must be a /16."
  type        = string
  validation {
    condition     = endswith(var.cidr, "/16")
    error_message = "cidr must be a /16 (subnet sizes are derived from it)."
  }
}

variable "azs" {
  description = "Availability zone names; one private and one public subnet per AZ (2 for nonprod, 3 for prod)."
  type        = list(string)
}

variable "single_nat_gateway" {
  description = "One shared NAT (cheaper, nonprod) or one per AZ (prod)."
  type        = bool
  default     = false
}

variable "cluster_name" {
  description = "EKS cluster name, used for subnet discovery tags."
  type        = string
  default     = null
}

variable "kms_key_arn" {
  description = "Key for the flow log group. Must allow CloudWatch Logs."
  type        = string
  default     = null
}

variable "flow_log_retention_days" {
  description = "Days VPC flow logs are kept in CloudWatch."
  type        = number
  default     = 365
}

variable "tags" {
  description = "Tags applied to every resource the module creates."
  type        = map(string)
  default     = {}
}
