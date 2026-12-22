variable "cluster_name" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "ebs_kms_key_arn" {
  description = "CMK for node volumes. null = AWS-managed aws/ebs key. A CMK policy must also allow the Auto Scaling service-linked role."
  type        = string
  default     = null
}

variable "node_groups" {
  type = map(object({
    instance_types = list(string)
    min_size       = number
    max_size       = number
    desired_size   = number
    capacity_type  = optional(string, "ON_DEMAND")
    ami_type       = optional(string, "AL2023_x86_64_STANDARD")
    disk_size_gb   = optional(number, 50)
    labels         = optional(map(string), {})
    taints = optional(list(object({
      key    = string
      value  = optional(string)
      effect = string
    })), [])
  }))
}

variable "tags" {
  type    = map(string)
  default = {}
}
