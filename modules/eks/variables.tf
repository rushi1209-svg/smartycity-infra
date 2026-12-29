variable "name" {
  description = "Cluster name. Also used in the control plane log group name."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes minor version of the control plane, e.g. 1.31."
  type        = string
}

variable "subnet_ids" {
  description = "Private subnets for the control plane ENIs and nodes."
  type        = list(string)
}

variable "secrets_kms_key_arn" {
  description = "Key for Kubernetes secrets envelope encryption."
  type        = string
}

variable "logs_kms_key_arn" {
  description = "Key for the control plane log group (must allow CloudWatch Logs)."
  type        = string
}

variable "log_retention_days" {
  description = "Days control plane logs are kept in CloudWatch."
  type        = number
  default     = 365
}

variable "endpoint_public_access" {
  description = "Public API endpoint. CI on GitHub-hosted runners needs it; use self-hosted runners in shared + private endpoint later."
  type        = bool
  default     = true
}

variable "public_access_cidrs" {
  description = "CIDRs allowed to reach the public endpoint."
  type        = list(string)
  default     = []
  validation {
    condition     = !contains(var.public_access_cidrs, "0.0.0.0/0")
    error_message = "Do not open the EKS API endpoint to 0.0.0.0/0."
  }
}

variable "admin_principal_arns" {
  description = "IAM roles with cluster-admin (platform team SSO roles). Not the Terraform apply role."
  type        = list(string)
  default     = []
}

variable "viewer_principal_arns" {
  description = "IAM roles with read access incl. secrets metadata (the Terraform plan role)."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags applied to every resource the module creates."
  type        = map(string)
  default     = {}
}
