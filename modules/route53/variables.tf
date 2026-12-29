variable "zone_name" {
  description = "DNS name of the hosted zone, e.g. example.com."
  type        = string
}

variable "create_zone" {
  description = "false = look up an existing public zone instead of creating one."
  type        = bool
  default     = true
}

variable "records" {
  description = "DNS records keyed by name. Use either records (values) or alias."
  type = map(object({
    type    = string
    ttl     = optional(number, 300)
    records = optional(list(string))
    alias = optional(object({
      name                   = string
      zone_id                = string
      evaluate_target_health = optional(bool, false)
    }))
  }))
  default = {}
}

variable "tags" {
  description = "Tags applied to every resource the module creates."
  type        = map(string)
  default     = {}
}
