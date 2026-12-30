variable "name" {
  description = "Name prefix for the WAF web ACL and its metrics."
  type        = string
}

variable "domain_names" {
  description = "Public hostnames served by the distribution. The first one is the certificate's primary name."
  type        = list(string)
}

variable "zone_id" {
  description = "Route 53 zone holding the domain_names (certificate validation and alias records)."
  type        = string
}

variable "origin_domain_name" {
  description = "DNS name of the gateway load balancer (Kong NLB/ALB)."
  type        = string
}

variable "origin_protocol_policy" {
  description = "Protocol CloudFront uses to reach the origin: http-only, https-only or match-viewer."
  type        = string
  default     = "https-only"
}

variable "price_class" {
  description = "PriceClass_200 includes India and Asia edge locations."
  type        = string
  default     = "PriceClass_200"
}

variable "waf_rate_limit" {
  description = "Max requests per 5 minutes per client IP before WAF blocks."
  type        = number
  default     = 2000
}

variable "tags" {
  description = "Tags applied to every resource the module creates."
  type        = map(string)
  default     = {}
}

variable "waf_log_retention_days" {
  description = "Days WAF request logs are kept in CloudWatch."
  type        = number
  default     = 365
}
